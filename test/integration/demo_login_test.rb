require "test_helper"

class DemoLoginTest < ActionDispatch::IntegrationTest
  setup do
    @previous_email = Rails.configuration.x.demo_user_email
    Rails.configuration.x.demo_user_email = "demo@example.com"

    Payment.create!(id: 1, title: "현금결제")
    UserType.create!(id: 1, title: "익명사용자만 사용")
    @branch = create_branch
    @demo = create_user("demo@example.com", @branch)
  end

  teardown { Rails.configuration.x.demo_user_email = @previous_email }

  test "demo button signs in without admin access" do
    get new_user_session_path
    assert_select "form[action=?]", demo_session_path

    post demo_session_path
    assert_redirected_to root_path
    get root_path
    assert_response :success

    get admin_admin_root_path
    assert_redirected_to new_user_session_path
  end

  test "demo is off when not configured" do
    Rails.configuration.x.demo_user_email = nil
    get new_user_session_path
    assert_select "form[action=?]", demo_session_path, count: 0

    post demo_session_path
    assert_redirected_to new_user_session_path
    get root_path
    assert_redirected_to new_user_session_path
  end

  test "admin account is refused as demo account" do
    make_admin(@demo)
    post demo_session_path
    assert_redirected_to new_user_session_path
  end

  test "previous admin session is cleared" do
    admin = create_user("owner@example.com", @branch)
    make_admin(admin)
    post user_session_path, params: { user: { email: admin.email, password: "a12345" } }
    assert session[:admin_id]

    post demo_session_path
    assert_nil session[:admin_id]
  end

  test "demo account cannot be deleted or edited" do
    post demo_session_path
    assert_no_difference("User.count") { delete user_registration_path }
    assert_redirected_to root_path
    get edit_user_registration_path
    assert_redirected_to root_path
  end

  test "member reads orders of own branch only" do
    other = create_branch
    ability = UserAbility.new(@demo)
    assert ability.can?(:read, Order.new(branch: @branch))
    assert ability.cannot?(:read, Order.new(branch: other))
  end

  test "login page has localized seo tags" do
    get new_user_session_path(locale: "en")
    assert_select "title", text: I18n.t("seo.title", locale: :en)
    assert_select "meta[name=description][content=?]", I18n.t("seo.description", locale: :en)
    assert_select "link[rel=canonical][href=?]", "http://www.example.com/users/login?locale=en"
    assert_select "link[rel=alternate][hreflang]", 5
    assert_select "meta[property='og:image'][content=?]", "http://www.example.com/og-image.png"
  end

  private

  def create_branch
    company = Company.create!(title: "회사")
    Branch.create!(company: company, title: "지점", branch_setting_attributes: {
      use_unique_number: true,
      branch_setting_user_type_attributes: { user_type_id: 1 },
      branch_setting_payments_attributes: [{ payment_id: 1 }]
    })
  end

  def create_user(email, branch)
    User.create!(email: email, branch: branch, name: "회원", password: "a12345", password_confirmation: "a12345")
  end

  def make_admin(user)
    Role.create!(id: 1, title: "전체관리자", role: "super_administrator")
    admin = Admin.create!(branch: user.branch, name: "관리자", role_admin_attributes: { role_id: 1 })
    UserAdmin.create!(user: user, admin: admin)
  end
end
