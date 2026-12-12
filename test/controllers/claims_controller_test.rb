require 'test_helper'

class ClaimsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @pot = pots(:general)
    @distribution = @pot.distributions.create!(number: 10, amount_in_base_units: 1_000)
    @pot.contributions.create!(member: members(:one), distribution: @distribution,
                               amount_in_base_units: 1_000, currency: 'AUD')
    sign_in users(:admin)
  end

  test 'requires sign in' do
    sign_out :user

    assert_requires_sign_in { post pot_distribution_claim_path(@pot, @distribution) }
  end

  test 'create claims a share for the current member' do
    assert_difference -> { @distribution.claims.count } => 1 do
      post pot_distribution_claim_path(@pot, @distribution)
    end

    assert @distribution.claimed_by?(members(:admin))
    assert_redirected_to pot_distribution_path(@pot, @distribution)
    assert_equal 'Claimed. Your share is issued when it closes.', flash[:notice]
  end

  test 'create refuses the contributor' do
    sign_in users(:one)

    assert_no_difference -> { Claim.count } do
      post pot_distribution_claim_path(@pot, @distribution)
    end

    assert_redirected_to pot_distribution_path(@pot, @distribution)
    assert_equal "Member can't claim from this distribution", flash[:alert]
  end

  test 'destroy withdraws the claim while open' do
    @distribution.claims.create!(member: members(:admin))

    assert_difference -> { @distribution.claims.count } => -1 do
      delete pot_distribution_claim_path(@pot, @distribution)
    end

    assert_equal 'Claim withdrawn.', flash[:notice]
  end

  test 'destroy keeps the claim once closed' do
    @distribution.claims.create!(member: members(:admin))
    @distribution.close!

    assert_no_difference -> { Claim.count } do
      delete pot_distribution_claim_path(@pot, @distribution)
    end

    assert_redirected_to pot_distribution_path(@pot, @distribution)
    assert_equal 'This distribution has closed.', flash[:alert]
  end

  test 'cannot claim in a pot the member is not in' do
    sign_in users(:one)
    pot = pots(:member_two_contributions)
    distribution = pot.distributions.create!(number: 1, amount_in_base_units: 1_000)

    post pot_distribution_claim_path(pot, distribution)

    assert_response :not_found
  end
end
