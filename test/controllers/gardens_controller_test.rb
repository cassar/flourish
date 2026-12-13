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

  test 'show has a pot tile for each member who has contributed, with bees for claims' do
    create_open_distribution.claims.create!(member: members(:two))
    sign_in users(:admin)

    get garden_path(gardens(:general))

    assert_select '[data-pot]', 1
    assert_select "a#pot_#{members(:one).id}[href=?]", garden_pot_path(gardens(:general), members(:one))
    assert_select "#pot_#{members(:one).id} [data-bee]", 1
    assert_select "#pot_#{members(:one).id}", text: /Open for claims/
    assert_select "#member_#{members(:one).id} svg", 0, 'bees hover without pots'
  end

  test 'my bee sits in the centre above my pot, with Contribute below it' do
    get garden_path(gardens(:general))

    assert_select 'section [data-person] [data-name]', 'You'
    assert_select 'section a[href=?] svg', garden_pot_path(gardens(:general), members(:one)), 1
    assert_select 'section svg + a[data-contribute], section a + a[data-contribute]', 'Contribute'
  end

  test 'show has an empty state for pots' do
    get garden_path(gardens(:general))

    assert_select 'p', text: 'No pots yet. Contribute to plant the first one.'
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
