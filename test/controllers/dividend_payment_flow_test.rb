require 'test_helper'

# Paying a dividend: the contributor sends it to the recipient's PayID and says so,
# then the recipient confirms it arrived.
class DividendPaymentFlowTest < ActionDispatch::IntegrationTest
  setup do
    @garden = gardens(:general)
    @distribution = @garden.distributions.create!(number: 10, amount_in_base_units: 5_000)
    @garden.contributions.create!(member: members(:one), distribution: @distribution,
                                  amount_in_base_units: 5_000, currency: 'AUD')
    @distribution.claims.create!(member: members(:admin))
    @distribution.close!
    @dividend = @distribution.dividends.sole
    members(:admin).update!(payid: 'admin@example.com')
  end

  test 'the contributor sees the PayID, amount and reference to pay' do
    sign_in users(:one)

    get dividend_path

    assert_response :success
    assert_select '[data-payid]', 'admin@example.com'
    assert_select 'dd', text: '$50.00 AUD'
    assert_select 'dd', text: 'Flourish #10'
    assert_select 'button', "I've paid #{members(:admin).display_name}"
  end

  test 'the contributor is told when the recipient has no PayID' do
    members(:admin).update!(payid: nil)
    sign_in users(:one)

    get dividend_path

    assert_select '[data-payid]', 0
    assert_select 'p', text: /hasn't added a PayID yet/
  end

  test 'the recipient can add a PayID while waiting to be paid' do
    members(:admin).update!(payid: nil)
    sign_in users(:admin)

    get dividend_path

    assert_select 'h1', 'Your dividend'
    assert_select '[data-payid-form]'
  end

  test 'the contributor marks it paid, recording the payout' do
    sign_in users(:one)

    assert_difference -> { PayOut.count } => 1 do
      post garden_distribution_dividend_payment_path(@garden, @distribution, @dividend)
    end

    assert_predicate @dividend.reload, :sent?
    assert_equal 5_000, @dividend.pay_out.amount_in_base_units
    assert_redirected_to dividend_path
    assert_equal "Marked as paid. They'll confirm when it arrives.", flash[:notice]
  end

  test 'only the contributor can mark it paid, and only once' do
    sign_in users(:admin)
    post garden_distribution_dividend_payment_path(@garden, @distribution, @dividend)

    assert_predicate @dividend.reload, :pending_payout?
    assert_equal 'Only the contributor can mark a pending dividend as paid.', flash[:alert]

    @dividend.mark_sent!
    sign_in users(:one)

    assert_no_difference -> { PayOut.count } do
      post garden_distribution_dividend_payment_path(@garden, @distribution, @dividend)
    end
    assert_equal 'Only the contributor can mark a pending dividend as paid.', flash[:alert]
  end

  test 'once sent, the recipient is asked to confirm it arrived' do
    @dividend.mark_sent!
    sign_in users(:admin)

    get dividend_path

    assert_select 'h2', 'Did it arrive?'
    assert_select 'p', text: /says they've sent \$50.00 AUD\s+to your PayID admin@example.com/
    assert_select 'button', 'Yes, I received it'
  end

  test 'the recipient confirms receipt' do
    @dividend.mark_sent!
    sign_in users(:admin)

    post garden_distribution_dividend_receipt_path(@garden, @distribution, @dividend)

    assert_predicate @dividend.reload, :paid_out?
    assert_redirected_to dividend_path
    assert_equal 'Thanks for confirming you received it.', flash[:notice]

    follow_redirect!

    assert_select '[data-dividend-status]', text: /Received/
  end

  test 'only the recipient can confirm receipt, and only once it is sent' do
    sign_in users(:admin)
    post garden_distribution_dividend_receipt_path(@garden, @distribution, @dividend)

    assert_predicate @dividend.reload, :pending_payout?
    assert_equal 'Only the recipient can confirm a dividend that has been sent.', flash[:alert]

    @dividend.mark_sent!
    sign_in users(:one)
    post garden_distribution_dividend_receipt_path(@garden, @distribution, @dividend)

    assert_predicate @dividend.reload, :sent?
  end

  private

  def dividend_path
    garden_distribution_dividend_path(@garden, @distribution, @dividend)
  end
end
