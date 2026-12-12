# A member asking for a share of an open distribution. When the distribution
# closes, everyone who claimed gets an equal dividend.
class Claim < ApplicationRecord
  belongs_to :distribution, touch: true
  belongs_to :member

  validates :member_id, uniqueness: { scope: :distribution_id }
  validate :distribution_open, on: :create
  validate :member_is_a_recipient, on: :create

  private

  def distribution_open
    errors.add(:distribution, :closed) unless distribution&.open?
  end

  def member_is_a_recipient
    return if distribution.nil? || member.nil?
    return if distribution.recipients.exists?(member.id)

    errors.add(:member, :not_a_recipient)
  end
end
