require 'test_helper'

class DividendsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @pot = pots(:general)
    @distribution = @pot.distributions.create!(number: 10, amount_in_base_units: 5_000)
    @pot.contributions.create!(member: members(:one), distribution: @distribution,
                               amount_in_base_units: 5_000, currency: 'AUD')
    @distribution.claims.create!(member: members(:admin))
    @distribution.close!
    @dividend = @distribution.dividends.sole
    members(:admin).update!(payid: 'admin@example.com')
  end

  test 'requires sign in' do
    assert_requires_sign_in { get dividend_path }
  end

  test 'other pot members can see the status but not act' do
    users(:two).confirm
    sign_in users(:two)

    get dividend_path

    assert_response :success
    assert_select 'form[action$="/payment"], form[action$="/receipt"], [data-payid-form]', 0
  end

  test 'dividends from another distribution are not found' do
    sign_in users(:one)

    get pot_distribution_dividend_path(@pot, distributions(:one), @dividend)

    assert_response :not_found
  end

  test 'a dividend from a distribution with no contribution still shows' do
    sign_in users(:one)

    get pot_distribution_dividend_path(@pot, distributions(:one), dividends(:one))

    assert_response :success
    assert_select '[data-dividend-status]', text: /Waiting for The contributor to pay/
  end

  private

  def dividend_path
    pot_distribution_dividend_path(@pot, @distribution, @dividend)
  end
end
