require 'test_helper'

class PayidsControllerTest < ActionDispatch::IntegrationTest
  setup { sign_in users(:one) }

  test 'requires sign in' do
    assert_requires_sign_in { patch payid_path, params: { member: { payid: 'me@example.com' } } }
  end

  test 'saves the current member PayID and goes back' do
    patch payid_path, params: { member: { payid: ' me@example.com ' } },
                      headers: { 'Referer' => garden_url(gardens(:general)) }

    assert_equal 'me@example.com', members(:one).reload.payid
    assert_redirected_to garden_url(gardens(:general))
    assert_equal 'PayID saved.', flash[:notice]
  end

  test 'rejects something that is not a PayID' do
    patch payid_path, params: { member: { payid: 'not a payid' } }

    assert_nil members(:one).reload.payid
    assert_redirected_to gardens_path
    assert_equal 'PayID must be an email address or Australian mobile number', flash[:alert]
  end
end
