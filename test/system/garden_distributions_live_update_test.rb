require 'application_system_test_case'

class GardenDistributionsLiveUpdateTest < ApplicationSystemTestCase
  test "a member's pot appears in the garden when they first contribute, without reloading the page" do
    sign_in_as users(:one)

    garden = gardens(:general)

    visit garden_path(garden)

    assert_no_selector "#pot_#{members(:two).id}"

    perform_enqueued_jobs do
      distribution = Distribution.create!(garden:, number: 3, amount_in_base_units: 500_000)
      garden.contributions.create!(member: members(:two), distribution:, amount_in_base_units: 500_000, currency: 'AUD')
    end

    assert_selector "#pot_#{members(:two).id}", text: 'Open for claims'
  end
end
