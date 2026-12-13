require 'test_helper'

class DistributionsControllerTest < ActionDispatch::IntegrationTest
  setup do
    sign_in users(:one)
  end

  test 'requires sign in' do
    assert_requires_sign_in { get garden_distribution_path(gardens(:general), distributions(:one)) }
  end

  test 'is addressed by its number within the garden' do
    path = garden_distribution_path(gardens(:general), distributions(:one))

    assert_equal "/gardens/#{gardens(:general).id}/distributions/1", path
  end

  test 'shows the total, date and who was paid' do
    get garden_distribution_path(gardens(:general), distributions(:one))

    assert_response :success
    assert_select 'h1', 'Distribution #1'
    assert_select 'p', text: '$1,234.56'
    assert_select 'p', text: distributions(:one).date_formatted

    recipients = css_select('[data-recipient]').map { |el| el.text.squish }

    assert_equal 4, recipients.size
    assert_includes recipients, "Member #{members(:two).id} Pending $5.00 HKD"
    assert_includes recipients, "Member #{members(:one).id} $1.00 AUD"
  end

  test 'shows a dividend whose member has since been removed' do
    members(:two).destroy # nullifies dividends(:pending_payout_two).member_id, as in production

    get garden_distribution_path(gardens(:general), distributions(:one))

    assert_response :success

    recipients = css_select('[data-recipient]').map { |el| el.text.squish }

    assert_includes recipients, 'Former member Pending $5.00 HKD'
  end

  test 'shows the contributor above the distribution' do
    get garden_distribution_path(gardens(:general), distributions(:two))

    assert_select '[data-contributor]', text: /Member #{members(:one).id}\s+\$1.00/
  end

  test 'omits the contributor when the distribution has no contribution' do
    get garden_distribution_path(gardens(:general), distributions(:one))

    assert_select '[data-contributor]', count: 0
  end

  test 'shows an empty state when no one was paid' do
    get garden_distribution_path(gardens(:general), distributions(:two))

    assert_select 'p', text: 'No one was paid from this distribution.'
  end

  test "can't see distributions of gardens I'm not in" do
    members(:one).garden_memberships.where(garden: gardens(:general)).destroy_all

    get garden_distribution_path(gardens(:general), distributions(:one))

    assert_response :not_found
  end

  test 'unknown distribution number is not found' do
    get garden_distribution_path(gardens(:general), 999)

    assert_response :not_found
  end

  test "pot page tiles link to the contributor's distributions" do
    get garden_pot_path(gardens(:general), members(:one))

    assert_select 'a[data-distribution][href=?]', garden_distribution_path(gardens(:general), distributions(:two))
  end

  test 'an open distribution lets other members claim and lists who has' do
    distribution = create_open_distribution
    distribution.claims.create!(member: members(:two))
    sign_in users(:admin)

    get garden_distribution_path(gardens(:general), distribution)

    assert_select '[data-claims] h2', 'Open for claims'
    assert_select 'button', 'Claim a share'
    assert_select '[data-claimant]', 1
    assert_select '[data-recipient]', 0
  end

  test 'a claimant can withdraw' do
    distribution = create_open_distribution
    distribution.claims.create!(member: members(:admin))
    sign_in users(:admin)

    get garden_distribution_path(gardens(:general), distribution)

    assert_select 'button', 'Withdraw claim'
  end

  test 'the contributor sees they will pay out claimants, with no claim button' do
    get garden_distribution_path(gardens(:general), create_open_distribution)

    assert_select '[data-claims] p', /You.ll pay out whoever claims/
    assert_select 'button', text: 'Claim a share', count: 0
    assert_select '[data-claims]', text: /No one has claimed yet/
  end
end
