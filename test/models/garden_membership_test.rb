require 'test_helper'

class GardenMembershipTest < ActiveSupport::TestCase
  test 'belongs to garden association' do
    assert_equal gardens(:general), garden_memberships(:general_admin).garden
  end

  test 'belongs to member association' do
    assert_equal members(:admin), garden_memberships(:general_admin).member
  end

  test 'a member can only have one membership per garden' do
    duplicate = GardenMembership.new(garden: gardens(:general), member: members(:one))

    assert_not duplicate.valid?
    assert_includes duplicate.errors[:member_id], 'has already been taken'
  end
end
