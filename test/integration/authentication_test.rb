require "test_helper"

class AuthenticationTest < ActionDispatch::IntegrationTest
  include ActionMailer::TestHelper

  setup do
    [[1, "현금결제"], [2, "카드결제"]].each { |id, title| Payment.create!(id: id, title: title) }
    UserType.create!(id: 1, title: "익명사용자만 사용")
    Role.create!(id: 1, title: "전체관리자", role: "super_administrator")
    @branch = Branch.create!(company: Company.create!(title: "회사"), title: "지점", branch_setting_attributes: {
      use_unique_number: true,
      branch_setting_user_type_attributes: { user_type_id: 1 },
      branch_setting_payments_attributes: [{ payment_id: 1 }]
    })
    @user = User.create!(email: "member@example.com", branch: @branch, name: "회원", password: "a12345", password_confirmation: "a12345")
  end

  teardown do
    OmniAuth.config.test_mode = false
    OmniAuth.config.mock_auth.delete(:google_oauth2)
  end

  test "signs in, returns to the requested page and signs out" do
    get orders_path
    assert_redirected_to new_user_session_path

    login(email: " Member@Example.com ")
    assert_redirected_to orders_path
    assert_equal 1, @user.sessions.count

    get new_user_session_path
    assert_redirected_to root_path

    delete destroy_user_session_path
    assert_redirected_to new_user_session_path
    assert_equal 0, @user.sessions.count
    get root_path
    assert_redirected_to new_user_session_path
  end

  test "rejects wrong passwords and malformed parameters" do
    [{ user: { email: @user.email, password: "wrong" } }, { user: { email: @user.email } }, { user: "x" }, {}].each do |params|
      post user_session_path, params: params
      assert_response :unprocessable_content
    end
    assert_equal 0, Session.count
  end

  test "accepts a password hashed by Devise and converts it" do
    legacy = BCrypt::Password.create("old-pass#{LegacyPassword::PEPPER}", cost: 4).to_s
    @user.update_column(:password_digest, legacy)

    login(password: "wrong")
    assert_response :unprocessable_content
    assert_equal legacy, @user.reload.password_digest

    login(password: "old-pass")
    assert_redirected_to root_path
    assert BCrypt::Password.new(@user.reload.password_digest).is_password?("old-pass")

    delete destroy_user_session_path
    login(password: "old-pass")
    assert_redirected_to root_path
  end

  test "admin access ends with the login session" do
    admin = Admin.create!(branch: @branch, name: "관리자", role_admin_attributes: { role_id: 1 })
    UserAdmin.create!(user: @user, admin: admin)
    login
    get admin_admin_root_path
    assert_response :success
    assert_select "#p_logout"

    @user.sessions.destroy_all
    get admin_admin_root_path
    assert_redirected_to new_user_session_path
  end

  test "signs up with a new store" do
    params = { title: "새 매장", user: { name: "점주", email: "new@example.com", password: "a12345", password_confirmation: "nope" } }
    assert_no_difference(["User.count", "Company.count"]) { post user_registration_path, params: params }
    assert_response :unprocessable_content

    params[:user][:password_confirmation] = "a12345"
    assert_difference(["User.count", "Company.count", "Admin.count"]) { post user_registration_path, params: params }
    assert_redirected_to root_path
    get admin_admin_root_path
    assert_response :success
  end

  test "resets the password with a mailed link" do
    login
    other = open_session
    get new_user_password_path
    assert_redirected_to root_path

    other.get new_user_password_path
    other.assert_response :success
    token = @user.password_reset_token
    mail = PasswordsMailer.reset(@user)
    assert_equal [@user.email], mail.to
    assert_match %r{http://www.example.com/users/password/edit\?token=}, mail.text_part.decoded

    other.get edit_user_password_path(token: token)
    other.assert_response :success
    ["", "short"].each do |password|
      other.put user_password_path, params: { token: token, user: { password: password, password_confirmation: password } }
      other.assert_response :unprocessable_content
    end
    other.put user_password_path, params: { token: token, user: { password: "changed1", password_confirmation: "changed1" } }
    other.assert_redirected_to new_user_session_path
    assert @user.reload.authenticate_password("changed1")
    assert_equal 0, @user.sessions.count

    # 한 번 쓴 링크는 다시 쓸 수 없다
    other.get edit_user_password_path(token: token)
    other.assert_redirected_to new_user_password_path
  end

  test "reset mail is sent only to members" do
    assert_enqueued_emails(1) { post user_password_path, params: { user: { email: @user.email } } }
    assert_redirected_to new_user_session_path
    assert_enqueued_emails(0) { post user_password_path, params: { user: { email: "none@example.com" } } }
    assert_redirected_to new_user_session_path
  end

  test "account changes require the current password" do
    get edit_user_registration_path
    assert_redirected_to new_user_session_path

    login
    get edit_user_registration_path
    assert_response :success

    patch user_registration_path, params: { user: { name: "바뀜", current_password: "wrong" } }
    assert_response :unprocessable_content
    assert_equal "회원", @user.reload.name

    patch user_registration_path, params: { user: { name: "바뀜", password: "", password_confirmation: "", current_password: "a12345" } }
    assert_redirected_to root_path
    assert_equal "바뀜", @user.reload.name
    assert @user.authenticate_password("a12345")

    other = @user.sessions.create!
    patch user_registration_path, params: { user: { password: "changed1", password_confirmation: "changed1", current_password: "a12345" } }
    assert @user.reload.authenticate_password("changed1")
    assert_not Session.exists?(other.id)
    get root_path
    assert_response :success
  end

  test "signs in with a linked social account" do
    provider = AuthenticationProvider.create!(name: "google_oauth2")
    UserAuthentication.create!(user: @user, authentication_provider: provider, uid: "42")
    OmniAuth.config.test_mode = true
    OmniAuth.config.mock_auth[:google_oauth2] = OmniAuth::AuthHash.new(provider: "google_oauth2", uid: "42", info: { email: "x@example.com", name: "x" })

    post user_omniauth_authorize_path(:google_oauth2)
    assert_redirected_to user_omniauth_callback_url(:google_oauth2)
    follow_redirect!
    assert_redirected_to root_path
    assert_equal 1, @user.sessions.count
  end

  test "social login failure returns to the login page" do
    OmniAuth.config.test_mode = true
    OmniAuth.config.mock_auth[:google_oauth2] = :access_denied
    get user_omniauth_callback_path(:google_oauth2)
    assert_redirected_to new_user_session_path
    assert_match "Access denied", flash[:alert]
  end

  private

  def login(email: @user.email, password: "a12345")
    post user_session_path, params: { user: { email: email, password: password } }
  end
end
