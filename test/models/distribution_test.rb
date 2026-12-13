require 'test_helper'

class DistributionTest < ActiveSupport::TestCase
  test 'has many amounts' do
    assert_includes distributions(:one).amounts, amounts(:one)

    distributions(:one).destroy!

    assert_raises ActiveRecord::RecordNotFound do
      amounts(:one).reload
    end
  end

  test 'has many dividends' do
    assert_includes distributions(:one).dividends, dividends(:one)
  end

  test 'has one contribution' do
    assert_equal contributions(:one), distributions(:two).contribution
  end

  test 'dependent nullify contribution' do
    distributions(:two).destroy!

    assert_nil contributions(:one).reload.distribution
  end

  test 'date_formatted' do
    distribution = Distribution.new(created_at: '1st January 2023 5:30am')

    assert_equal 'Sun, 01 Jan 2023', distribution.date_formatted
  end

  test 'number is nil' do
    error = assert_raises ActiveRecord::RecordInvalid do
      distributions(:two).update! number: nil
    end

    assert_match(/Number can't be blank/, error.message)
  end

  test 'duplicate number' do
    error = assert_raises ActiveRecord::RecordInvalid do
      distributions(:two).update! number: distributions(:one).number
    end

    assert_match(/has already been taken/, error.message)
  end

  test 'name persisted' do
    assert_equal '#1', distributions(:one).name
  end

  test 'name new' do
    assert_equal '#0', Distribution.new.name
  end

  test 'to_param' do
    assert_equal '1', distributions(:one).to_param
  end

  test 'logs activity after creation' do
    assert_difference 'ActivityLog.count' do
      Distribution.create!(number: 999, garden: gardens(:general))
    end

    assert_equal 'Distribution #999 created', ActivityLog.last.message
  end

  test "contributor_id is the contribution's member" do
    assert_equal members(:one).id, distributions(:two).contributor_id
  end

  test 'contributor_id is nil without a contribution' do
    assert_nil distributions(:one).contributor_id
  end

  test 'recipients are everyone in the garden except the contributor' do
    recipients = distributions(:two).recipients

    assert_includes recipients, members(:admin)
    assert_includes recipients, members(:two)
    assert_not_includes recipients, members(:one)
  end

  test 'amount is the paid out total in AUD' do
    assert_equal Money.new(123_456, 'AUD'), distributions(:one).amount
  end

  test 'amount_formatted_without_currency' do
    assert_equal '$1,234.56', distributions(:one).amount_formatted_without_currency
  end

  test 'closes a day after it is created unless told otherwise' do
    freeze_time do
      distribution = Distribution.create!(number: 999, garden: gardens(:general))

      assert_equal 1.day.from_now, distribution.closes_at
      assert_predicate distribution, :open?
    end
  end

  test 'due is open distributions past their closing time' do
    due = Distribution.create!(number: 998, garden: gardens(:general), closes_at: 1.minute.ago)
    Distribution.create!(number: 999, garden: gardens(:general))

    assert_equal [due], Distribution.due.to_a
  end
end
