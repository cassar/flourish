require 'test_helper'

class RailsPulseTest < ActionDispatch::IntegrationTest
  setup do
    @original_token = RailsPulse.configuration.api_token
    RailsPulse.configuration.api_token = 'test-token'
  end

  teardown do
    RailsPulse.configuration.api_token = @original_token
  end

  test 'hides the dashboard from signed-out visitors' do
    get '/rails_pulse'

    assert_response :not_found
  end

  test 'hides the dashboard from signed-in users' do
    sign_in users(:one)

    %w[/rails_pulse /rails_pulse/queries /rails_pulse/requests /rails_pulse/jobs].each do |path|
      get path

      assert_response :not_found
    end
  end

  test 'refuses API requests without the right token' do
    [{}, { 'X-Rails-Pulse-Token' => 'wrong' }].each do |headers|
      get '/rails_pulse/api/v1/queries', headers: headers

      assert_response :unauthorized
    end
  end

  test 'refuses every API request when no token is configured' do
    RailsPulse.configuration.api_token = nil

    get '/rails_pulse/api/v1/queries', headers: { 'X-Rails-Pulse-Token' => '' }

    assert_response :unauthorized
  end

  test 'lets the token past authentication' do
    get '/rails_pulse/api/v1/queries', headers: { 'X-Rails-Pulse-Token' => 'test-token' }

    assert_not_equal 401, response.status
  end
end
