require 'application_system_test_case'

class GardensIndexLiveUpdateTest < ApplicationSystemTestCase
  test "the gardens list updates a garden's member count when someone leaves without reloading the page" do
    sign_in_as users(:one)

    membership = garden_memberships(:general_active)

    visit gardens_path

    assert_text '4 people'

    perform_enqueued_jobs do
      membership.destroy!
    end

    assert_text '3 people'
    assert_no_text '4 people'
  end
end
