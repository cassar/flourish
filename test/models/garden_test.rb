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

  test 'distribution_by_number! finds a distribution by its number within the garden' do
    assert_equal distributions(:one), gardens(:general).distribution_by_number!(1)
  end

  test 'distribution_by_number! raises when no distribution has that number in the garden' do
    assert_raises(ActiveRecord::RecordNotFound) { gardens(:general).distribution_by_number!(999) }
  end
end
