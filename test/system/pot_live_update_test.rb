require 'application_system_test_case'

class PotLiveUpdateTest < ApplicationSystemTestCase
  test "a pot's member list updates when someone leaves without reloading the page" do
    sign_in_as users(:one)

    pot = pots(:general)
    membership = pot_memberships(:general_active)
    member = members(:active)

    visit pot_path(pot)

    assert_text member.display_name
    assert_text '4 people'

    perform_enqueued_jobs do
      membership.destroy!
    end

    assert_no_text member.display_name
    assert_text '3 people'
  end
end
