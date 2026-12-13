require 'test_helper'

class GardenTest < ActiveSupport::TestCase
  test 'is valid without a name' do
    assert_predicate Garden.new, :valid?
  end

  test 'has many garden memberships' do
    assert_includes gardens(:general).garden_memberships, garden_memberships(:general_admin)
  end

  test 'has many members through garden memberships' do
    assert_includes gardens(:general).members, members(:admin)
  end

  test 'display_name' do
    assert_equal "Garden #{gardens(:general).id}", gardens(:general).display_name
  end
end
