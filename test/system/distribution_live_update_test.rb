require 'application_system_test_case'

class DistributionLiveUpdateTest < ApplicationSystemTestCase
  test 'a pending payout becomes paid without reloading the page' do
    sign_in_as users(:one)

    garden = gardens(:general)
    distribution = distributions(:one)
    dividend = dividends(:pending_payout_two)
    recipient_name = dividend.member.display_name

    visit garden_distribution_path(garden, distribution)

    within(:xpath, "//div[@data-recipient='true'][contains(., '#{recipient_name}')]") do
      assert_text 'Pending'
    end

    perform_enqueued_jobs do
      pay_out!(dividend, identifier: 'distribution-live-update-test-payout')
    end

    within(:xpath, "//div[@data-recipient='true'][contains(., '#{recipient_name}')]") do
      assert_no_text 'Pending'
    end
  end
end
