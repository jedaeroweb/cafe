require "test_helper"

# 관리자는 UserAdmin 이 있는 회원이다
class AdminAdminTest < ActionDispatch::IntegrationTest
  setup do
    Payment.create!(id: 1, title: "현금결제")
    UserType.create!(id: 1, title: "익명사용자만 사용")
    { 1 => "super_administrator", 2 => "administrator", 4 => "operator" }.each { |id, role| Role.create!(id: id, title: "역할#{id}", role: role) }
    @branch = Branch.create!(company: Company.create!(title: "회사"), title: "본점", branch_setting_attributes: {
      use_unique_number: true, branch_setting_user_type_attributes: { user_type_id: 1 }, branch_setting_payments_attributes: [{ payment_id: 1 }]
    })
    @owner = create_user("owner@example.com", 1)
    @staff = create_user("staff@example.com", 4)
    @member = create_user("member@example.com")
    login(@owner)
  end

  test "lists only members with admin access" do
    get admin_admins_path
    assert_select "tbody tr", 2
    assert_select "tbody td", "역할4"
    # 본인은 해제할 수 없다
    assert_select "tbody a[data-turbo-method=delete]", 1
    get admin_admin_path(@member)
    assert_response :not_found
    get admin_branch_path(@branch)
    assert_select ".stat-card__value", "2"
  end

  test "adds an admin who can sign in" do
    get new_admin_admin_path
    assert_select "select[name='user[user_admin_attributes][role_id]'] option[value='4']"
    values = { name: "새 직원", email: "new@example.com", password: "a12345", user_admin_attributes: { role_id: "" } }
    assert_no_difference(["User.count", "UserAdmin.count"]) { post admin_admins_path, params: { user: values } }
    assert_response :unprocessable_content
    assert_select ".alert-danger li", /권한/

    values[:user_admin_attributes][:role_id] = 4
    post admin_admins_path, params: { user: values }
    created = User.find_by!(email: "new@example.com")
    assert_redirected_to admin_admin_path(created)
    assert_equal [@branch, true], [created.branch, created.role?(:operator)]

    login(created)
    get admin_admin_root_path
    assert_response :success
    get admin_admins_path
    assert_response :forbidden
  end

  test "changes the role of others but not of oneself" do
    get edit_admin_admin_path(@staff)
    assert_response :success
    assert_select "select[name='user[user_admin_attributes][role_id]'] option[selected][value='4']"
    get admin_admin_path(@staff)
    assert_select "dd", "역할4"
    patch admin_admin_path(@staff), params: { user: { name: "직원", user_admin_attributes: { role_id: 2 } } }
    assert_redirected_to admin_admin_path(@staff)
    assert_equal [2, 2], [@staff.reload.user_admin.role_id, UserAdmin.count]

    get edit_admin_admin_path(@owner)
    assert_select "select[name='user[user_admin_attributes][role_id]']", 0
    patch admin_admin_path(@owner), params: { user: { name: "주인", user_admin_attributes: { role_id: 4 } } }
    assert_equal 1, @owner.reload.user_admin.role_id

    patch admin_admin_path(@staff), params: { user: { name: "직원", user_admin_attributes: { role_id: "" } } }
    assert_response :unprocessable_content
    assert @staff.reload.admin?
  end

  test "makes a member an admin and back from the member screen" do
    member_session = open_session
    member_session.post user_session_path, params: { user: { email: @member.email, password: "a12345" } }
    role = ->(user, id) { patch admin_user_path(user), params: { user: { name: user.name, user_admin_attributes: { role_id: id } } } }

    get edit_admin_user_path(@member)
    assert_select "select[name='user[user_admin_attributes][role_id]'] option[value='']", "일반 회원"
    role.(@member, "")
    assert_redirected_to admin_user_path(@member)
    assert_not @member.reload.admin?

    role.(@member, 4)
    assert_equal [true, 1], @member.reload.then { |user| [user.role?(:operator), user.user_admins_count] }
    # 이미 로그인해 있던 회원도 바로 들어갈 수 있다
    member_session.get admin_admin_root_path
    assert_equal 200, member_session.response.status

    # 권한 칸 없이 저장하면 그대로 둔다
    patch admin_user_path(@member), params: { user: { name: "회원" } }
    assert @member.reload.admin?

    role.(@member, "")
    assert_equal [false, 0], @member.reload.then { |user| [user.admin?, user.user_admins_count] }
    member_session.get admin_admin_root_path
    assert_equal 302, member_session.response.status

    # 본인 권한은 회원 화면으로도 바꾸지 못한다
    get edit_admin_user_path(@owner)
    assert_select "select[name='user[user_admin_attributes][role_id]']", 0
    ["", 4].each { |id| role.(@owner, id) }
    assert @owner.reload.role?(:super_administrator)
  end

  test "only those who manage admins can give access" do
    login(@staff)
    get edit_admin_user_path(@member)
    assert_select "select[name='user[user_admin_attributes][role_id]']", 0
    patch admin_user_path(@member), params: { user: { name: "회원", user_admin_attributes: { role_id: 4 } } }
    assert_not @member.reload.admin?
    patch admin_user_path(@owner), params: { user: { name: "주인", user_admin_attributes: { role_id: "" } } }
    assert @owner.reload.admin?
    post admin_users_path, params: { user: { name: "새 회원", email: "x@example.com", password: "a12345", user_admin_attributes: { role_id: 1 } } }
    assert_not User.find_by!(email: "x@example.com").admin?

    manager = create_user("manager@example.com", 2)
    login(manager)
    patch admin_user_path(@member), params: { user: { name: "회원", user_admin_attributes: { role_id: 1 } } }
    assert_response :forbidden
    assert_not @member.reload.admin?
  end

  test "the public demo account cannot become an admin" do
    previous = Rails.configuration.x.demo_user_email
    Rails.configuration.x.demo_user_email = @member.email
    patch admin_user_path(@member), params: { user: { name: "체험", user_admin_attributes: { role_id: 1 } } }
    assert_not @member.reload.admin?
  ensure
    Rails.configuration.x.demo_user_email = previous
  end

  test "removing admin access keeps the member" do
    delete admin_admin_path(@owner)
    assert @owner.reload.admin?
    delete admin_admin_path(@staff)
    assert_redirected_to admin_admins_path
    assert_equal [false, 0], @staff.reload.then { |user| [user.admin?, user.user_admins_count] }
  end

  test "access ends as soon as it is removed" do
    login(@staff)
    get admin_admin_root_path
    assert_response :success
    @staff.user_admin.destroy!
    get admin_admin_root_path
    assert_redirected_to new_user_session_path
  end

  test "lower roles cannot touch higher ones" do
    manager = create_user("manager@example.com", 2)
    login(manager)
    get edit_admin_admin_path(@owner)
    assert_response :forbidden
    [[:patch, admin_admin_path(@owner), { user: { name: "x", password: "hacked1" } }],
     [:delete, admin_admin_path(@owner), {}],
     [:delete, admin_user_path(@owner), {}],
     [:patch, admin_admin_path(@staff), { user: { name: "x", user_admin_attributes: { role_id: 1 } } }]].each do |verb, path, params|
      public_send(verb, path, params: params)
      assert_response :forbidden, "#{verb} #{path}"
    end
    assert_equal [true, true, 4], [@owner.reload.admin?, @owner.authenticate("a12345").present?, @staff.reload.user_admin.role_id]

    # 운영자는 관리자를 저장할 수도 없다 (수정 화면만 막히지 않는다)
    login(@staff)
    [admin_admin_path(@owner), admin_admin_path(@staff), admin_branch_path(@branch)].each do |path|
      patch path, params: { user: { name: "x" }, branch: { title: "x" } }
      assert_response :forbidden, path
    end
  end

  test "registers an order from the admin screen" do
    product = Product.create!(branch: @branch, title: "라떼", price: 4000)
    post admin_orders_path, params: { payment_method: 1, order: { user_id: @member.id, price: 0, discount: 0, payment: 0, order_products_attributes: { "0" => { product_id: product.id, quantity: 2 } } } }
    assert_equal [@member, 8000, "현금결제"], Order.last.then { |order| [order.user, order.payment, order.payments.first.title] }
  end

  private

  def create_user(email, role_id = nil)
    user = User.create!(email: email, branch: @branch, name: email[/\w+/], password: "a12345")
    UserAdmin.create!(user: user, role_id: role_id) if role_id
    user
  end

  def login(user)
    delete destroy_user_session_path
    post user_session_path, params: { user: { email: user.email, password: "a12345" } }
  end
end
