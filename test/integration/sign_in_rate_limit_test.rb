require 'test_helper'

class SignInRateLimitTest < ActionDispatch::IntegrationTest
  test 'blocks sign-in attempts after ten in three minutes' do
    Users::SessionsController.cache_store.expects(:increment)
      .with('rate-limit:users/sessions:127.0.0.1', 1, expires_in: 3.minutes)
      .times(11).returns(*1..11)

    10.times do
      post user_session_path, params: { user: { email: 'nobody@example.com', password: 'wrong' } }

      assert_response :unprocessable_entity
    end

    post user_session_path, params: { user: { email: 'nobody@example.com', password: 'wrong' } }

    assert_redirected_to new_user_session_path
    assert_equal I18n.t('controllers.users.sessions.rate_limited'), flash[:alert]
  end
end
