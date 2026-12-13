class Member < ApplicationRecord
  belongs_to :user

  has_many :dividends, dependent: :nullify
  has_many :contributions, dependent: :nullify
  has_many :notification_preferences, dependent: :destroy
  has_many :claims, dependent: :destroy

  has_many :garden_memberships, dependent: :destroy
  has_many :gardens, through: :garden_memberships

  accepts_nested_attributes_for :notification_preferences

  broadcasts_refreshes

  validates :paypalme_handle, uniqueness: { allow_nil: true, case_sensitive: false }
  encrypts :paypalme_handle, deterministic: true, downcase: true

  # An Australian PayID: an email address or mobile number that bank payments can be sent to.
  encrypts :payid
  normalizes :payid, with: ->(payid) { (payid.include?('@') ? payid.strip : payid.delete(' ')).presence }
  validates :payid, length: { maximum: 254 }, format: {
    with: /\A([^@\s]+@[^@\s]+\.[^@\s]+|(\+?61|0)4\d{8})\z/, allow_nil: true, message: :invalid_payid
  }

  include CurrencyValidator

  scope :active, lambda {
    joins(:user).merge(User.active)
  }

  scope :inactive, lambda {
    joins(:user).merge(User.inactive)
  }

  def display_name
    name.presence || "Member #{id}"
  end

  def pay_outs_disabled?
    paypalme_handle.blank?
  end

  def create_notification_preferences!
    NotificationPreference.notification_names.each_key do |notification_name|
      notification_preferences.create! notification_name:
    end
  end
end
