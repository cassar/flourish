require 'test_helper'

class ClaimsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @garden = gardens(:general)
    @distribution = create_open_distribution
    sign_in users(:admin)
  end

  test 'requires sign in' do
    sign_out :user

    assert_requires_sign_in { post garden_distribution_claim_path(@garden, @distribution) }
  end

  test 'create claims a share for the current member' do
    assert_difference -> { @distribution.claims.count } => 1 do
      post garden_distribution_claim_path(@garden, @distribution)
    end

    assert @distribution.claimed_by?(members(:admin))
    assert_redirected_to garden_distribution_path(@garden, @distribution)
    assert_equal 'Claimed. Your share is issued when it closes.', flash[:notice]
  end

  test 'create refuses the contributor' do
    sign_in users(:one)

    assert_no_difference -> { Claim.count } do
      post garden_distribution_claim_path(@garden, @distribution)
    end

    assert_redirected_to garden_distribution_path(@garden, @distribution)
    assert_equal "Member can't claim from this distribution", flash[:alert]
  end

  test 'destroy withdraws the claim while open' do
    @distribution.claims.create!(member: members(:admin))

    assert_difference -> { @distribution.claims.count } => -1 do
      delete garden_distribution_claim_path(@garden, @distribution)
    end

    assert_equal 'Claim withdrawn.', flash[:notice]
  end

  test 'destroy keeps the claim once closed' do
    @distribution.claims.create!(member: members(:admin))
    @distribution.close!

    assert_no_difference -> { Claim.count } do
      delete garden_distribution_claim_path(@garden, @distribution)
    end

    assert_redirected_to garden_distribution_path(@garden, @distribution)
    assert_equal 'This distribution has closed.', flash[:alert]
  end

  test 'cannot claim in a garden the member is not in' do
    sign_in users(:one)
    garden = gardens(:member_two_contributions)
    distribution = garden.distributions.create!(number: 1, amount_in_base_units: 1_000)

    post garden_distribution_claim_path(garden, distribution)

    assert_response :not_found
  end
end
