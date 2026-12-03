require 'application_system_test_case'

class PotsIndexNewPotLiveUpdateTest < ApplicationSystemTestCase
  test 'the pots list shows a pot the member just joined without reloading the page' do
    sign_in_as users(:one)

    other_pot = pots(:member_two_contributions)

    visit pots_path

    assert_no_text "Pot #{other_pot.id}"

    perform_enqueued_jobs do
      PotMembership.create!(pot: other_pot, member: members(:one))
    end

    assert_text "Pot #{other_pot.id}"
  end
end
