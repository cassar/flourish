require 'test_helper'

class ClaimTest < ActiveSupport::TestCase
  setup do
    @distribution = pots(:general).distributions.create!(number: 10, amount_in_base_units: 1_000)
    pots(:general).contributions.create!(member: members(:one), distribution: @distribution,
                                         amount_in_base_units: 1_000, currency: 'AUD')
  end

  test 'a pot member can claim an open distribution' do
    assert Claim.create!(distribution: @distribution, member: members(:two))
  end

  test 'touches the distribution so its page refreshes' do
    assert_changes -> { @distribution.reload.updated_at } do
      travel 1.minute do
        Claim.create!(distribution: @distribution, member: members(:two))
      end
    end
  end

  test 'one claim per member' do
    Claim.create!(distribution: @distribution, member: members(:two))
    claim = Claim.new(distribution: @distribution, member: members(:two))

    assert_not claim.valid?
    assert_includes claim.errors[:member_id], 'has already been taken'
  end

  test 'the contributor cannot claim their own distribution' do
    claim = Claim.new(distribution: @distribution, member: members(:one))

    assert_not claim.valid?
    assert_includes claim.errors[:member], "can't claim from this distribution"
  end

  test 'someone outside the pot cannot claim' do
    claim = Claim.new(distribution: @distribution, member: members(:has_paypalme_handle))

    assert_not claim.valid?
    assert_includes claim.errors[:member], "can't claim from this distribution"
  end

  test 'cannot claim a closed distribution' do
    claim = Claim.new(distribution: distributions(:one), member: members(:two))

    assert_not claim.valid?
    assert_includes claim.errors[:distribution], 'is closed'
  end

  test 'needs a distribution and a member' do
    claim = Claim.new

    assert_not claim.valid?
    assert_includes claim.errors[:distribution], 'must exist'
    assert_includes claim.errors[:member], 'must exist'
  end
end
