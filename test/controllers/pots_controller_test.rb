require 'test_helper'

class PotsControllerTest < ActionDispatch::IntegrationTest
  setup { sign_in users(:one) }

  test 'requires sign in' do
    assert_requires_sign_in { get garden_pot_path(gardens(:general), members(:one)) }
  end

  test "shows a member's pot and the distributions from their contributions, newest first" do
    open_distribution = create_open_distribution
    sign_in users(:admin)

    get garden_pot_path(gardens(:general), members(:one))

    assert_response :success
    assert_select 'h1', "#{members(:one).display_name}'s pot"
    assert_select 'svg', minimum: 1
    tiles = css_select('[data-distribution]').pluck('href')

    assert_equal [garden_distribution_path(gardens(:general), open_distribution),
                  garden_distribution_path(gardens(:general), distributions(:two))], tiles
    assert_select '[data-distribution]', text: /Open for claims/
  end

  test 'calls my own pot mine, with an empty state before I contribute' do
    sign_in users(:admin)

    get garden_pot_path(gardens(:general), members(:admin))

    assert_select 'h1', 'Your pot'
    assert_select 'p', text: 'No distributions yet.'
  end

  test "can't see pots of people outside the garden" do
    get garden_pot_path(gardens(:general), members(:has_paypalme_handle))

    assert_response :not_found
  end
end
