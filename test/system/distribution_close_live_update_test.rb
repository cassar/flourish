require 'application_system_test_case'

class DistributionCloseLiveUpdateTest < ApplicationSystemTestCase
  test 'a distribution closes without reloading the page once its claim window passes' do
    sign_in_as users(:one)

    garden = gardens(:general)
    distribution = garden.distributions.create!(number: 10, amount_in_base_units: 1_000, closes_at: 1.minute.ago)

    visit garden_distribution_path(garden, distribution)

    assert_text(/open for claims/i)
    assert_text 'No one has claimed yet.'

    perform_enqueued_jobs do
      CloseDueDistributionsJob.perform_now
    end

    assert_no_text(/open for claims/i)
    assert_text 'No one was paid from this distribution.'
  end
end
