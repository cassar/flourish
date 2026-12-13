require 'application_system_test_case'

class GardenBeesAndFlowersLiveUpdateTest < ApplicationSystemTestCase
  test 'a bee lands on the pot when someone claims, and it blooms once they confirm payment' do
    sign_in_as users(:one)
    garden = gardens(:general)
    distribution = create_open_distribution

    visit garden_path(garden)

    within("#pot_#{members(:one).id}") { assert_no_selector '[data-bee]' }

    perform_enqueued_jobs { distribution.claims.create!(member: members(:two)) }

    within("#pot_#{members(:one).id}") { assert_selector '[data-bee]', count: 1 }

    perform_enqueued_jobs do
      distribution.close!
      dividend = distribution.dividends.sole
      dividend.mark_sent!
      dividend.paid_out!
    end

    within("#pot_#{members(:one).id}") do
      assert_no_selector '[data-bee]'
      assert_selector '[data-flower]', count: 1
    end
  end
end
