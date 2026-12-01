require 'application_system_test_case'

class PotsIndexLiveUpdateTest < ApplicationSystemTestCase
  test "the pots list updates a pot's member count when someone leaves without reloading the page" do
    sign_in_as users(:one)

    membership = pot_memberships(:general_active)

    visit pots_path

    assert_text '4 people'

    perform_enqueued_jobs do
      membership.destroy!
    end

    assert_text '3 people'
    assert_no_text '4 people'
  end
end
