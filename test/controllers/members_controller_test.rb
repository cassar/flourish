require 'test_helper'

class MembersControllerTest < ActionDispatch::IntegrationTest
  setup do
    sign_in users(:one)
  end

  test 'requires sign in' do
    assert_requires_sign_in { get garden_member_path(gardens(:general), members(:two)) }
  end

  test 'garden page bubbles link to the member' do
    get garden_path(gardens(:general))

    assert_select 'a[data-person][href=?]', garden_member_path(gardens(:general), members(:two)),
                  text: "🐝 Member #{members(:two).id}"
  end

  test 'shows the member with their dividends in this garden' do
    get garden_member_path(gardens(:general), members(:one))

    assert_response :success
    assert_select 'h1', "Member #{members(:one).id}"

    dividends = css_select('[data-dividend]').map { |el| el.text.squish }

    assert_equal 3, dividends.size
    date = dividends(:one).created_at.strftime('%a, %-d %b %Y')

    assert_includes dividends, "Distribution #1 Pending #{date} $5.00 AUD"
    assert_select 'a[data-dividend][href=?]', garden_distribution_path(gardens(:general), distributions(:one))
  end

  test 'shows a dividend whose created_at the database returned as a String' do
    Dividend.any_instance.stubs(:created_at).returns('2024-10-14 00:00:00')

    get garden_member_path(gardens(:general), members(:one))

    assert_response :success
  end

  test "shows the member's pot with a flower for each of their latest confirmed dividends" do
    distribution = create_open_distribution
    distribution.claims.create!(member: members(:admin))
    distribution.close!
    distribution.dividends.sole.tap(&:mark_sent!).paid_out!

    get garden_member_path(gardens(:general), members(:one))

    assert_select '[data-member-pot] [data-flower]', 1
  end

  test 'shows no pot for a member who has not contributed' do
    get garden_member_path(gardens(:general), members(:two))

    assert_select '[data-member-pot]', 0
  end

  test 'shows only contributions made to this garden' do
    get garden_member_path(gardens(:member_one_contributions), members(:one))

    assert_select '[data-contribution]', count: 1
    assert_select '[data-dividend]', count: 0
    assert_select 'p', text: 'No dividends yet.'

    get garden_member_path(gardens(:general), members(:one))

    assert_select '[data-contribution]', count: 0
    assert_select 'p', text: 'No contributions yet.'
  end

  test 'shows a contribution that has no distribution yet' do
    Contribution.create!(member: members(:one), garden: gardens(:general), amount_in_base_units: 500,
                         transaction_identifier: 'awaiting_distribution')

    get garden_member_path(gardens(:general), members(:one))

    assert_select 'div[data-contribution]', text: /Awaiting distribution/
    assert_select 'a[data-contribution]', count: 0
  end

  test "can't see members of gardens I'm not in" do
    get garden_member_path(gardens(:member_two_contributions), members(:two))

    assert_response :not_found
  end

  test "can't see someone who isn't in the garden" do
    get garden_member_path(gardens(:member_one_contributions), members(:two))

    assert_response :not_found
  end
end
