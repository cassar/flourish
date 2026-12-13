require 'test_helper'

class GardenMembershipsControllerTest < ActionDispatch::IntegrationTest
  setup do
    sign_in users(:one)
  end

  test 'requires sign in' do
    assert_requires_sign_in { delete garden_membership_path(gardens(:general)) }
  end

  test 'leaving a garden removes me but keeps the garden and its history' do
    assert_difference 'GardenMembership.count', -1 do
      assert_no_difference %w[Garden.count Distribution.count Contribution.count] do
        delete garden_membership_path(gardens(:general))
      end
    end

    assert_redirected_to gardens_path
    assert_equal "You left Garden #{gardens(:general).id}.", flash[:notice]
    assert_not_includes gardens(:general).members, members(:one)
  end

  test "can't leave a garden I'm not in" do
    assert_no_difference 'GardenMembership.count' do
      delete garden_membership_path(gardens(:member_two_contributions))
    end

    assert_response :not_found
  end
end
