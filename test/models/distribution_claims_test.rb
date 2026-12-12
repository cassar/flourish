require 'test_helper'

class DistributionClaimsTest < ActiveSupport::TestCase
  test 'claimed_by?' do
    distribution = open_distribution
    distribution.claims.create!(member: members(:two))

    assert distribution.claimed_by?(members(:two))
    assert_not distribution.claimed_by?(members(:admin))
  end

  test 'close! issues an equal pending dividend to everyone who claimed' do
    distribution = open_distribution(cents: 900)
    [members(:two), members(:admin), members(:active)].each { |member| distribution.claims.create!(member:) }

    distribution.close!

    assert_not distribution.open?
    dividends = distribution.dividends.includes(:amount)

    assert_equal [members(:two), members(:admin), members(:active)].sort_by(&:id), dividends.map(&:member).sort_by(&:id)
    assert_equal([300] * 3, dividends.map { |dividend| dividend.amount.amount_in_base_units })
    assert dividends.all?(&:pending_payout?)
    assert_equal 'Distribution #10 closed with 3 claims', ActivityLog.last.message
  end

  test 'close! gives leftover cents to the earliest claimants so nothing is lost' do
    distribution = open_distribution(cents: 1_000)
    claimants = [members(:two), members(:admin), members(:active)]
    claimants.each_with_index do |member, index|
      travel_to(index.minutes.from_now) { distribution.claims.create!(member:) }
    end

    distribution.close!

    shares = claimants.index_with do |member|
      distribution.dividends.find_by!(member:).amount.amount_in_base_units
    end

    assert_equal({ members(:two) => 334, members(:admin) => 333, members(:active) => 333 }, shares)
    assert_equal 1_000, shares.values.sum
  end

  test 'close! skips anyone whose share would be zero cents' do
    distribution = open_distribution(cents: 2)
    [members(:two), members(:admin), members(:active)].each { |member| distribution.claims.create!(member:) }

    distribution.close!

    assert_equal([1, 1], distribution.dividends.map { |dividend| dividend.amount.amount_in_base_units })
  end

  test 'close! with no claims just closes' do
    distribution = open_distribution

    assert_no_difference -> { Dividend.count } do
      distribution.close!
    end

    assert_not distribution.open?
    assert_equal 'Distribution #10 closed with 0 claims', ActivityLog.last.message
  end

  test 'close! issues nothing from an empty distribution' do
    distribution = open_distribution(cents: 0)
    distribution.claims.create!(member: members(:two))

    assert_no_difference -> { Dividend.count } do
      distribution.close!
    end
  end

  test 'close! only issues dividends once' do
    distribution = open_distribution
    distribution.claims.create!(member: members(:two))
    distribution.close!

    assert_no_difference -> { Dividend.count } do
      distribution.close!
    end
  end

  test 'destroying a distribution destroys its claims' do
    distribution = open_distribution
    claim = distribution.claims.create!(member: members(:two))

    distribution.destroy!

    assert_not Claim.exists?(claim.id)
  end

  private

  def open_distribution(cents: 1_000)
    distribution = pots(:general).distributions.create!(number: 10, amount_in_base_units: cents)
    pots(:general).contributions.create!(member: members(:one), distribution:,
                                         amount_in_base_units: [cents, 1].max, currency: 'AUD')
    distribution
  end
end
