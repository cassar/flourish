class Dividend < ApplicationRecord
  # pending_payout: waiting for the contributor to pay it.
  # sent: the contributor says they've paid; waiting for the recipient to confirm.
  # paid_out: the recipient confirmed they received it.
  enum :status, {
    pending_payout: 1,
    sent: 3,
    paid_out: 2
  }

  belongs_to :member, touch: true
  belongs_to :amount, touch: true

  has_one :distribution, through: :amount
  has_one :pay_out, dependent: :destroy

  scope :in_garden, ->(garden) { joins(amount: :distribution).where(distributions: { garden_id: garden.id }) }

  validate :not_to_the_contributor, if: -> { member_id_changed? || amount_id_changed? }

  after_update_commit :log_status_change, if: :saved_change_to_status?

  # The contributor confirms they've paid this dividend to the recipient's PayID.
  def mark_sent!
    transaction do
      create_pay_out!(amount_in_base_units: amount.amount_in_base_units, currency: amount.currency,
                      transaction_identifier: "payid-dividend-#{id}")
      sent!
    end
  end

  def badge
    { 'pending_payout' => 'Pending', 'sent' => 'Sent' }[status]
  end

  private

  def not_to_the_contributor
    return if member_id.nil? || member_id != amount&.distribution&.contributor_id

    errors.add(:member, :is_distribution_contributor)
  end

  def log_status_change
    ActivityLog.create(message: "Payout requested by #{member.user.email}") if pending_payout?
  end
end
