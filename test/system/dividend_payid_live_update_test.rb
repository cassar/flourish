require 'application_system_test_case'

class DividendPayidLiveUpdateTest < ApplicationSystemTestCase
  test "the recipient's PayID appears on the payment page once they add it, without reloading" do
    sign_in_as users(:one)

    garden = gardens(:general)
    distribution = create_open_distribution
    distribution.claims.create!(member: members(:two))
    distribution.close!
    dividend = distribution.dividends.sole

    visit garden_distribution_dividend_path(garden, distribution, dividend)

    assert_text "hasn't added a PayID yet"

    perform_enqueued_jobs { members(:two).update!(payid: '0412345678') }

    assert_no_text "hasn't added a PayID yet"
    assert_selector '[data-payid]', text: '0412345678'
  end
end
