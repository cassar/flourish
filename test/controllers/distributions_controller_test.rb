require 'test_helper'

class DistributionsControllerTest < ActionDispatch::IntegrationTest
  setup do
    sign_in users(:one)
  end

  test 'requires sign in' do
    assert_requires_sign_in { get pot_distribution_path(pots(:general), distributions(:one)) }
  end

  test 'is addressed by its number within the pot' do
    path = pot_distribution_path(pots(:general), distributions(:one))

    assert_equal "/pots/#{pots(:general).id}/distributions/1", path
  end

  test 'shows the total, date and who was paid' do
    get pot_distribution_path(pots(:general), distributions(:one))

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

    get pot_distribution_path(pots(:general), distributions(:one))

    assert_response :success

    recipients = css_select('[data-recipient]').map { |el| el.text.squish }

    assert_includes recipients, 'Former member Pending $5.00 HKD'
  end

  test 'shows the contributor above the distribution' do
    get pot_distribution_path(pots(:general), distributions(:two))

    assert_select '[data-contributor]', text: /Member #{members(:one).id}\s+\$1.00/
  end

  test 'omits the contributor when the distribution has no contribution' do
    get pot_distribution_path(pots(:general), distributions(:one))

    assert_select '[data-contributor]', count: 0
  end

  test 'shows an empty state when no one was paid' do
    get pot_distribution_path(pots(:general), distributions(:two))

    assert_select 'p', text: 'No one was paid from this distribution.'
  end

  test "can't see distributions of pots I'm not in" do
    members(:one).pot_memberships.where(pot: pots(:general)).destroy_all

    get pot_distribution_path(pots(:general), distributions(:one))

    assert_response :not_found
  end

  test 'unknown distribution number is not found' do
    get pot_distribution_path(pots(:general), 999)

    assert_response :not_found
  end

  test 'pot page tiles link to the distribution' do
    get pot_path(pots(:general))

    assert_select 'a[data-distribution][href=?]', pot_distribution_path(pots(:general), distributions(:one))
  end

  test 'an open distribution lets other members claim and lists who has' do
    distribution = open_distribution
    distribution.claims.create!(member: members(:two))
    sign_in users(:admin)

    get pot_distribution_path(pots(:general), distribution)

    assert_select '[data-claims] h2', 'Open for claims'
    assert_select 'button', 'Claim a share'
    assert_select '[data-claimant]', 1
    assert_select '[data-recipient]', 0
  end

  test 'a claimant can withdraw' do
    distribution = open_distribution
    distribution.claims.create!(member: members(:admin))
    sign_in users(:admin)

    get pot_distribution_path(pots(:general), distribution)

    assert_select 'button', 'Withdraw claim'
  end

  test 'the contributor sees they will pay out claimants, with no claim button' do
    get pot_distribution_path(pots(:general), open_distribution)

    assert_select '[data-claims] p', /You.ll pay out whoever claims/
    assert_select 'button', text: 'Claim a share', count: 0
    assert_select '[data-claims]', text: /No one has claimed yet/
  end

  private

  def open_distribution
    distribution = pots(:general).distributions.create!(number: 10, amount_in_base_units: 1_000)
    pots(:general).contributions.create!(member: members(:one), distribution:,
                                         amount_in_base_units: 1_000, currency: 'AUD')
    distribution
  end
end
