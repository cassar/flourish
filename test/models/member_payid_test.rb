require 'test_helper'

class MemberPayidTest < ActiveSupport::TestCase
  test 'payid accepts an email or Australian mobile, ignoring spaces in numbers' do
    member = members(:one)

    member.update!(payid: ' me@example.com ')

    assert_equal 'me@example.com', member.payid

    member.update!(payid: '0412 345 678')

    assert_equal '0412345678', member.payid

    member.update!(payid: '+61412345678')

    assert_equal '+61412345678', member.payid
  end

  test 'payid blank is nil' do
    members(:one).update!(payid: '  ')

    assert_nil members(:one).payid
  end

  test 'payid rejects anything else' do
    member = members(:one)

    assert_not member.update(payid: '02 9999 9999')
    assert_includes member.errors[:payid], 'must be an email address or Australian mobile number'
  end
end
