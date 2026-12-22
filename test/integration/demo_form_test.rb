require "test_helper"

class DemoFormTest < ActionDispatch::IntegrationTest
  KEYS = %w[DEMO DEMO_USER_LOGIN DEMO_USER_PASSWORD DEMO_ADMIN_LOGIN DEMO_ADMIN_PASSWORD].freeze

  setup do
    @env = ENV.to_h.slice(*KEYS)
    KEYS.each { |key| ENV.delete(key) }

    Payment.create!(id: 1, title: "현금결제")
    UserType.create!(id: 1, title: "익명사용자만 사용")
    @branch = Branch.create!(company: Company.create!(title: "회사"), title: "지점", branch_setting_attributes: {
      use_unique_number: true,
      branch_setting_user_type_attributes: { user_type_id: 1 },
      branch_setting_payments_attributes: [{ payment_id: 1 }]
    })
    @owner = create_user("user1@jedaeroweb.co.kr")
    @member = create_user("user2@jedaeroweb.co.kr")
    Role.create!(id: 1, title: "전체관리자", role: "super_administrator")
    @admin = Admin.create!(branch: @branch, name: "관리자", role_admin_attributes: { role_id: 1 })
    UserAdmin.create!(user: @owner, admin: @admin)
  end

  teardown { KEYS.each { |key| ENV[key] = @env[key] } }

  test "forms are empty unless DEMO is true" do
    [nil, "", "false"].each do |value|
      ENV["DEMO"] = value
      assert_equal [nil, nil], form_values(:user)
      assert_select "#no-sns-id"
      assert_equal [nil, nil], form_values(:admin)
    end
  end

  test "accounts can be changed with environment variables" do
    ENV.update("DEMO" => "true", "DEMO_USER_LOGIN" => "a@example.com", "DEMO_USER_PASSWORD" => "pw-a",
               "DEMO_ADMIN_LOGIN" => "b@example.com", "DEMO_ADMIN_PASSWORD" => "pw-b")
    assert_equal ["a@example.com", "pw-a"], form_values(:user)
    assert_equal ["b@example.com", "pw-b"], form_values(:admin)
  end

  test "submitting the filled member form signs in" do
    ENV["DEMO"] = "true"
    email, password = form_values(:user)
    assert_select "#no-sns-id", count: 0
    assert_select "#no-sns-login[style*='display:none']", count: 0

    post user_session_path, params: { user: { email: email, password: password } }
    assert_redirected_to root_path
    assert_nil session[:admin_id]

    # 공개된 계정이므로 수정하거나 탈퇴할 수 없다
    assert_no_difference("User.count") { delete user_registration_path }
    assert_redirected_to root_path
  end

  test "submitting the filled admin form opens the admin page" do
    ENV["DEMO"] = "true"
    email, password = form_values(:admin)
    post admin_session_path, params: { admin: { email: email, password: password } }
    assert_redirected_to admin_admin_root_path
    assert_equal @admin.id, session[:admin_id]
    follow_redirect!
    assert_response :success
  end

  test "admin login refuses members and wrong passwords" do
    [[@member.email, "a12345"], [@owner.email, "wrong"], ["none@example.com", "a12345"]].each do |email, password|
      post admin_session_path, params: { admin: { email: email, password: password } }
      assert_response :unprocessable_entity
      assert_select "input[name='admin[email]'][value=?]", email
      assert_nil session[:admin_id]
    end
    post admin_session_path
    assert_response :unprocessable_entity
  end

  private

  def form_values(type)
    get "/#{type}s/login"
    assert_response :success
    %w[email password].map { |field| css_select("input[name='#{type}[#{field}]']").first["value"] }
  end

  def create_user(email)
    User.create!(email: email, branch: @branch, name: "회원", password: "a12345", password_confirmation: "a12345")
  end
end
