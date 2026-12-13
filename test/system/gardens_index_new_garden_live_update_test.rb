require 'application_system_test_case'

class GardensIndexNewPotLiveUpdateTest < ApplicationSystemTestCase
  test 'the gardens list shows a garden the member just joined without reloading the page' do
    sign_in_as users(:one)

    other_garden = gardens(:member_two_contributions)

    visit gardens_path

    assert_no_text "Garden #{other_garden.id}"

    perform_enqueued_jobs do
      GardenMembership.create!(garden: other_garden, member: members(:one))
    end

    assert_text "Garden #{other_garden.id}"
  end
end
