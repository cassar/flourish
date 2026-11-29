require 'application_system_test_case'

class MemberLiveUpdateTest < ApplicationSystemTestCase
  test "a member's pending payout becomes paid without reloading the page" do
    sign_in_as users(:one)

    pot = pots(:general)
    member = members(:two)
    dividend = dividends(:pending_payout_two)

    visit pot_member_path(pot, member)

    within("[data-dividend='true']") do
      assert_text 'Pending'
    end

    perform_enqueued_jobs do
      dividend.update!(status: :paid_out)
      PayOut.create!(
        dividend: dividend,
        currency: 'AUD',
        amount_in_base_units: dividend.amount.amount_in_base_units,
        fees_in_base_units: 0,
        transaction_identifier: 'member-live-update-test-payout'
      )
    end

    within("[data-dividend='true']") do
      assert_no_text 'Pending'
    end
  end
end
