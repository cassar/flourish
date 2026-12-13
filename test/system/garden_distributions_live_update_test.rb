require 'application_system_test_case'

class GardenDistributionsLiveUpdateTest < ApplicationSystemTestCase
  test "a garden's distributions list updates when a new distribution is created without reloading the page" do
    sign_in_as users(:one)

    garden = gardens(:general)

    visit garden_path(garden)

    assert_text '$1,234.56'
    assert_no_text '$5,000.00'

    perform_enqueued_jobs do
      Distribution.create!(garden: garden, number: 3, amount_in_base_units: 500_000)
    end

    assert_text '$5,000.00'
  end
end
