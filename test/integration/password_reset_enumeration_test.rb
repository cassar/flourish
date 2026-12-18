require 'test_helper'

# Flourish has no self sign-up: every account belongs to an invited member, so the
# forgot-password and resend-confirmation forms must not reveal which emails are
# registered, or an attacker could enumerate members to target.
class PasswordResetEnumerationTest < ActionDispatch::IntegrationTest
  test 'forgot password responds the same for a registered and an unregistered email' do
    post user_password_path, params: { user: { email: users(:one).email } }
    registered = [response.status, flash[:notice].to_s]

    post user_password_path, params: { user: { email: 'definitely-not-a-member@example.com' } }
    unregistered = [response.status, flash[:notice].to_s]

    assert_equal registered, unregistered
  end

  test 'resend confirmation responds the same for a registered and an unregistered email' do
    post user_confirmation_path, params: { user: { email: users(:one).email } }
    registered = [response.status, flash[:notice].to_s]

    post user_confirmation_path, params: { user: { email: 'definitely-not-a-member@example.com' } }
    unregistered = [response.status, flash[:notice].to_s]

    assert_equal registered, unregistered
  end
end
