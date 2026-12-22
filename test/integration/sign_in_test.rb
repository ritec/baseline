require "test_helper"

class SignInTest < ActionDispatch::IntegrationTest
  test "pages need a signed-in user" do
    get dashboard_url
    assert_redirected_to new_session_url
  end

  test "signing in shows the dashboard" do
    post session_url, params: { email_address: users(:one).email_address, password: "password" }
    assert_redirected_to root_url
    follow_redirect!
    assert_response :success
    get notifications_url
    assert_response :success
  end

  test "wrong password is rejected" do
    post session_url, params: { email_address: users(:one).email_address, password: "nope" }
    assert_redirected_to new_session_url
  end
end
