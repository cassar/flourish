class User < ApplicationRecord
  ADMIN_EMAIL = (Rails.application.credentials.admin_email || 'admin@flourish.test').freeze

  # Include default devise modules. Others available are:
  # :lockable, :timeoutable and :omniauthable
  devise :database_authenticatable, :recoverable,
         :rememberable, :validatable, :confirmable, :trackable

  has_one :member, dependent: :destroy

  scope :admin, lambda {
    where(email: ADMIN_EMAIL)
  }

  scope :active, lambda {
    admin.invert_where
      .where.not(last_sign_in_at: nil)
  }

  scope :inactive, lambda {
    admin.invert_where
      .where(last_sign_in_at: nil)
  }

  scope :distribution_preview_notify_enabled, -> { notify_enabled_for(NotificationPreference.distribution_preview) }
  scope :distribution_settled_notify_enabled, -> { notify_enabled_for(NotificationPreference.distribution_settled) }

  def self.notify_enabled_for(notification_name)
    joins(member: :notification_preferences)
      .where(notification_preferences: { id: notification_name, enabled: true })
  end

  def admin?
    email == ADMIN_EMAIL
  end
end
