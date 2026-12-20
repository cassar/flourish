require 'simplecov'

SimpleCov.start 'rails' do
  enable_coverage :branch
  merge_timeout 3600
  minimum_coverage line: 100, branch: 100

  group 'Models',      'app/models'
  group 'Controllers', 'app/controllers'
  group 'Services',    'app/services'
  group 'Jobs',        'app/jobs'

  skip 'app/jobs/application_job.rb'
  skip 'app/channels/application_cable/channel.rb'
  skip 'app/channels/application_cable/connection.rb'
end

ENV['RAILS_ENV'] ||= 'test'
require_relative '../config/environment'
require 'rails/test_help'
require 'mocha/minitest'
require 'webmock/minitest'

module ActiveSupport
  class TestCase
    # Run tests in parallel with specified workers
    parallelize(workers: :number_of_processors)

    parallelize_setup do |worker|
      SimpleCov.command_name "#{SimpleCov.command_name}-#{worker}"
    end

    parallelize_teardown do
      SimpleCov.result
    end

    # Setup all fixtures in test/fixtures/*.yml for all tests in alphabetical order.
    fixtures :all

    # Add more helper methods to be used by all tests here...
    include Devise::Test::IntegrationHelpers

    def assert_requires_sign_in
      sign_out :user

      yield

      assert_redirected_to new_user_session_path
    end

    def create_open_distribution(cents: 1_000)
      distribution = gardens(:general).distributions.create!(number: 10, amount_in_base_units: cents)
      gardens(:general).contributions.create!(member: members(:one), distribution:,
                                              amount_in_base_units: [cents, 1].max, currency: 'AUD')
      distribution
    end

    def create_sent_dividend(cents: 5_000, recipient: members(:admin))
      distribution = create_open_distribution(cents:)
      distribution.claims.create!(member: recipient)
      distribution.close!
      dividend = distribution.dividends.sole
      recipient.update!(payid: 'admin@example.com')
      dividend
    end

    def stub_eu_central_bank_request
      stub_request(:get, 'https://www.ecb.europa.eu/stats/eurofxref/eurofxref-daily.xml')
        .with(
          headers: {
            'Accept' => '*/*',
            'Accept-Encoding' => 'gzip;q=1.0,deflate;q=0.6,identity;q=0.3',
            'User-Agent' => 'Ruby'
          }
        )
        .to_return(status: 200, body: File.read('test/fixtures/files/eurofxref-daily.xml'), headers: {})
    end
  end
end
