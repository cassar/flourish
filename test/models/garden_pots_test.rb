require 'test_helper'

class GardenPotsTest < ActiveSupport::TestCase
  setup do
    @garden = gardens(:general)
    @distribution = create_open_distribution
  end

  test 'a pot for each member, in the order they joined' do
    members = @garden.garden_memberships.order(:id).map(&:member)

    assert_equal members, @garden.pots.map(&:member)
  end

  test "a member's pot has grown once they've contributed" do
    assert pot_for(members(:one)).grown
    assert_not pot_for(members(:two)).grown
  end

  test 'a claim on an open distribution is a bee on the contributor’s pot' do
    @distribution.claims.create!(member: members(:two))
    pot = pot_for(members(:one))

    assert_equal @distribution, pot.open_distribution
    assert_equal [members(:two)], pot.bees.map(&:member)
    assert_empty pot.flowers
    assert_empty pot_for(members(:two)).bees
  end

  test 'a bee stays until its dividend is confirmed received, then becomes a flower' do
    @distribution.claims.create!(member: members(:two))
    @distribution.close!
    dividend = @distribution.dividends.sole

    assert_nil pot_for(members(:one)).open_distribution
    assert_equal ["dividend_#{dividend.id}"], pot_for(members(:one)).bees.map(&:key)

    dividend.mark_sent!

    assert_equal 1, pot_for(members(:one)).bees.size

    dividend.paid_out!
    pot = pot_for(members(:one))

    assert_empty pot.bees
    assert_equal [dividend], pot.flowers
  end

  test "other gardens' claims and dividends stay out" do
    other = gardens(:member_one_contributions)
    distribution = other.distributions.create!(number: 1, amount_in_base_units: 100)
    other.contributions.create!(member: members(:one), distribution:, amount_in_base_units: 100, currency: 'AUD')
    distribution.claims.create!(member: members(:admin))

    assert_empty pot_for(members(:one)).bees
  end

  test 'pot_for finds one member’s pot' do
    assert_equal members(:one), @garden.pot_for(members(:one)).member
  end

  private

  def pot_for(member)
    @garden.pots.find { |pot| pot.member == member }
  end
end
