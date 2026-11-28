require 'application_system_test_case'

class DistributionLiveUpdateTest < ApplicationSystemTestCase
  test 'a pending payout becomes paid without reloading the page' do
    sign_in_as users(:one)

    pot = pots(:general)
    distribution = distributions(:one)
    dividend = dividends(:pending_payout_two)
    recipient_name = dividend.member.display_name

    visit pot_distribution_path(pot, distribution)

    within(:xpath, "//div[@data-recipient='true'][contains(., '#{recipient_name}')]") do
      assert_text 'Pending'
    end

    perform_enqueued_jobs do
      dividend.update!(status: :paid_out)
      PayOut.create!(
        dividend: dividend,
        currency: 'AUD',
        amount_in_base_units: dividend.amount.amount_in_base_units,
        fees_in_base_units: 0,
        transaction_identifier: 'distribution-live-update-test-payout'
      )
    end

    within(:xpath, "//div[@data-recipient='true'][contains(., '#{recipient_name}')]") do
      assert_no_text 'Pending'
    end
  end
end
