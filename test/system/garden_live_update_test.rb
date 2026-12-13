require 'application_system_test_case'

class GardenLiveUpdateTest < ApplicationSystemTestCase
  test "a garden's member list updates when someone leaves without reloading the page" do
    sign_in_as users(:one)

    garden = gardens(:general)
    membership = garden_memberships(:general_active)
    member = members(:active)

    visit garden_path(garden)

    assert_selector "#pot_#{member.id}"
    assert_selector '[data-person]', count: 4

    perform_enqueued_jobs do
      membership.destroy!
    end

    assert_no_selector "#pot_#{member.id}"
    assert_selector '[data-person]', count: 3
  end

  test 'a bee shows its name on hover' do
    sign_in_as users(:one)
    visit garden_path(gardens(:general))

    bee = find("#pot_#{members(:two).id} [data-person]")

    assert_no_text "Member #{members(:two).id}"
    bee.hover

    assert_text "Member #{members(:two).id}"
  end
end
