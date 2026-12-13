class Distribution < ApplicationRecord
  belongs_to :garden, touch: true

  has_many :amounts, dependent: :destroy
  has_many :dividends, through: :amounts
  # The one contribution this distribution pays out.
  has_one :contribution, dependent: :nullify
  has_many :expenses, dependent: :nullify
  has_many :claims, dependent: :destroy
  has_many :claimants, through: :claims, source: :member

  # How long members have to claim a share before a distribution closes.
  CLAIM_WINDOW = 1.day

  validates :number, uniqueness: { scope: :garden_id }, presence: true

  before_validation(on: :create) { self.closes_at ||= Time.current + CLAIM_WINDOW }

  scope :due, -> { where(closed_at: nil, closes_at: ..Time.current) }

  broadcasts_refreshes

  after_create_commit :log_activity

  # Total paid out, in AUD.
  def amount
    Money.new(amount_in_base_units, 'AUD')
  end

  def amount_formatted_without_currency
    amount.format(with_currency: false)
  end

  # The member whose contribution this distribution pays out.
  def contributor_id
    contribution&.member_id
  end

  # Everyone in the garden who can receive a dividend from this distribution.
  def recipients
    garden.members.where.not(id: contributor_id)
  end

  def open?
    closed_at.nil?
  end

  def claimed_by?(member)
    claims.exists?(member_id: member.id)
  end

  # Closes the distribution and issues everyone who claimed an equal dividend,
  # pending payout by the contributor. Any leftover cents go one each to the
  # earliest claimants, so the dividends always add up to the full amount.
  # Safe to call more than once: only the first call issues dividends.
  def close!
    closed = transaction do
      next false unless mark_closed == 1

      # mark_closed updates the row directly, skipping callbacks, so touch to
      # broadcast the refresh ourselves (and reach the garden's page, via touch: true).
      touch # rubocop:disable Rails/SkipsModelValidations
      issue_dividends
      true
    end
    return unless closed

    reload
    log_closed
  end

  def date_formatted
    created_at.to_datetime.strftime('%a, %d %b %Y')
  end

  def name
    "##{number || 0}"
  end

  def to_param
    number.to_s
  end

  private

  # A conditional update rather than a lock (SQLite has no row locks), so if two
  # closers race only one of them goes on to issue dividends. Returns the
  # number of rows it closed: 1, or 0 if it was already closed.
  def mark_closed
    Distribution.where(id:, closed_at: nil).update_all(closed_at: Time.current) # rubocop:disable Rails/SkipsModelValidations
  end

  def issue_dividends
    shares_by_cents.each do |cents, members|
      amount = amounts.create!(currency: 'AUD', amount_in_base_units: cents)
      members.each { |member| amount.dividends.create!(member:, status: :pending_payout) }
    end
  end

  # Claimants grouped by the cents each receives: an equal split, with any
  # remainder going a cent each to the earliest claimants.
  def shares_by_cents
    members = claimants.order('claims.created_at, claims.id').to_a
    return {} if members.empty?

    share, remainder = amount_in_base_units.divmod(members.size)
    { share + 1 => members.first(remainder), share => members.drop(remainder) }
      .reject { |cents, group| cents.zero? || group.empty? }
  end

  def log_closed
    count = claims.size
    ActivityLog.create(message: "Distribution #{name} closed with #{count} #{'claim'.pluralize(count)}")
  end

  def log_activity
    ActivityLog.create(message: "Distribution #{name} created")
  end
end
