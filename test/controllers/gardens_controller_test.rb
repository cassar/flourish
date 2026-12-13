require 'test_helper'

class GardensControllerTest < ActionDispatch::IntegrationTest
  setup do
    sign_in users(:one)
  end

  test 'requires sign in' do
    assert_requires_sign_in { get gardens_path }
  end

  test 'signing in lands on the gardens index' do
    sign_out :user
    users(:one).update!(password: 'password')

    post user_session_path, params: { user: { email: users(:one).email, password: 'password' } }

    assert_redirected_to gardens_path
  end

  test 'index shows a card for each of my gardens with its people count' do
    get gardens_path

    assert_response :success
    assert_select 'article.card', count: 2
    assert_select 'article.card', text: /Garden #{gardens(:general).id}\s+4 people/
    assert_select 'article.card', text: /Garden #{gardens(:member_one_contributions).id}\s+2 people/
    assert_select 'article.card', text: /Garden #{gardens(:member_two_contributions).id}\b/, count: 0
  end

  test 'index cards link to each garden' do
    get gardens_path

    assert_select 'article.card a[href=?]', garden_path(gardens(:general))
  end

  test 'show lists the people in the garden' do
    members(:admin).update!(name: 'Luke')

    get garden_path(gardens(:general))

    assert_response :success
    assert_select 'h1', "Garden #{gardens(:general).id}"
    assert_select 'section a[data-contribute][href=?]', new_garden_contribution_path(gardens(:general)), 'Contribute'
    people = css_select('[data-person] [data-name]').map { |name| name.text.squish }

    assert_equal 4, people.size
    assert_includes people, 'Luke'
    assert_equal 'You', people.first, 'my own bee sits in the centre'
    assert_includes people, "Member #{members(:two).id}"
    assert_select '[data-person] [data-name].hidden', 4, 'names show only on hover or tap'
  end

  test 'show gives each member a pot, with bees for claims' do
    create_open_distribution.claims.create!(member: members(:two))

    get garden_path(gardens(:general))

    assert_select '[data-pot]', 4
    assert_select "#pot_#{members(:one).id} svg", 1
    assert_select "#pot_#{members(:two).id} svg", 0, 'no pot until they contribute'
    assert_select 'section [data-person] [data-name]', 'You'
    assert_select "#pot_#{members(:one).id} [data-bee]", 1
    assert_select "#pot_#{members(:one).id} a[data-contribute]", 1, 'my own pot is how I contribute'
    assert_select "#pot_#{members(:two).id} [data-bee]", 0

    sign_in users(:admin)
    get garden_path(gardens(:general))

    assert_select "#pot_#{members(:one).id} a[href=?]", garden_distribution_path(gardens(:general), 10)
  end

  test 'my pot shows even before I contribute, as the way to contribute' do
    get garden_path(gardens(:general))

    assert_select "#pot_#{members(:one).id} a[data-contribute] svg", 1
  end

  test 'show lists distribution totals, newest first' do
    get garden_path(gardens(:general))

    totals = css_select('[data-distribution]').map { |tile| tile.text.squish }

    assert_equal ['$0.00 AUD', '$1,234.56 AUD'], totals
  end

  test 'show has an empty state for distributions' do
    get garden_path(gardens(:member_one_contributions))

    assert_select 'p', text: 'No distributions yet.'
  end

  test "can't see gardens I'm not in" do
    get garden_path(gardens(:member_two_contributions))

    assert_response :not_found
  end

  test 'index shows an empty state' do
    members(:one).garden_memberships.destroy_all

    get gardens_path

    assert_select 'p', text: 'No gardens yet.'
  end

  test 'create makes a garden with me in it' do
    assert_difference 'Garden.count', 1 do
      post gardens_path
    end

    assert_redirected_to gardens_path
    assert_equal [members(:one)], Garden.last.members
  end

  test 'show offers to leave the garden' do
    get garden_path(gardens(:general))

    assert_select 'form[action=?][data-turbo-confirm][data-confirm-button=Leave]',
                  garden_membership_path(gardens(:general))
    assert_select 'dialog#confirm-dialog'
  end
end
