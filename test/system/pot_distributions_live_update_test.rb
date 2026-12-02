require 'application_system_test_case'

class PotDistributionsLiveUpdateTest < ApplicationSystemTestCase
  test "a pot's distributions list updates when a new distribution is created without reloading the page" do
    sign_in_as users(:one)

    pot = pots(:general)

    visit pot_path(pot)

    assert_text '$1,234.56'
    assert_no_text '$5,000.00'

    perform_enqueued_jobs do
      Distribution.create!(pot: pot, number: 3, amount_in_base_units: 500_000)
    end

    assert_text '$5,000.00'
  end
end
