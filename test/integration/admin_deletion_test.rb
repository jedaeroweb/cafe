require "test_helper"

class AdminDeletionTest < ActionDispatch::IntegrationTest
  setup do
    Payment.create!(id: 1, title: "현금결제")
    UserType.create!(id: 1, title: "익명사용자만 사용")
    Role.create!(id: 1, title: "전체관리자", role: "super_administrator")
    Role.create!(id: 5, title: "부운영자", role: "sub_operator")
    @company = Company.create!(title: "회사")
    @branch = create_branch(@company)
    @category = ProductCategory.create!(branch: @branch, title: "음료")
    @product = create_product("라떼")
    @owner = create_user("owner@example.com")
    @member = create_user("member@example.com")
    UserAdmin.create!(user: @owner, role_id: 1)
    post user_session_path, params: { user: { email: @owner.email, password: "a12345" } }
  end

  test "deletes products and categories without orders" do
    @product.update!(content: "<div>설명</div>")
    delete admin_product_path(@product)
    assert_redirected_to admin_products_url
    assert_not Product.exists?(@product.id)

    inner = create_product("모카")
    delete admin_product_category_path(@category)
    assert_redirected_to admin_product_categories_url
    assert_not ProductCategory.exists?(@category.id)
    assert_not Product.exists?(inner.id)
  end

  test "keeps ordered products and their categories" do
    @product.update!(content: "<div>설명</div>")
    create_order(@member)
    [admin_product_path(@product), admin_product_category_path(@category)].each do |path|
      delete path
      follow_redirect!
      assert_select ".flash.alert-danger", /주문 기록/
    end
    assert_equal ["라떼", "설명"], [@product.reload.title, @product.content.to_plain_text]
  end

  test "deletes a member and keeps the orders" do
    order = create_order(@member)
    Point.create!(user_point: UserPoint.create!(user: @member), point: 100)
    delete admin_user_path(@member)
    assert_redirected_to admin_users_url
    assert_not User.exists?(@member.id)
    assert_equal [0, 0], [UserPoint.count, Point.count]
    assert_nil order.reload.user_id

    get admin_orders_path
    assert_select "td", "삭제된 회원"
    [admin_order_path(order), edit_admin_order_path(order)].each do |path|
      get path
      assert_response :success
    end
    assert order.update(discount: 100)
  end

  test "does not delete the signed in member or members of another branch" do
    delete admin_user_path(@owner)
    follow_redirect!
    assert_select ".flash.alert-danger"

    other = create_user("other@example.com", create_branch(Company.create!(title: "다른 회사")))
    delete admin_user_path(other)
    assert_response :not_found
    assert User.exists?(@owner.id) && User.exists?(other.id)
  end

  test "protects branches" do
    second = create_branch(@company)
    foreign = create_branch(Company.create!(title: "다른 회사"))
    create_order(@member, second)

    [@branch, second].each do |branch|
      delete admin_branch_path(branch)
      assert_redirected_to admin_branches_url
      assert flash[:alert].present?
    end
    delete admin_branch_path(foreign)
    assert_response :not_found
    get admin_branch_switch_path(foreign)
    assert_response :not_found
    assert_equal 3, Branch.count

    get admin_branch_switch_path(second)
    assert_equal second.id, session[:branch_id]
  end

  test "roles without delete permission cannot delete" do
    UserAdmin.last.update!(role_id: 5)
    delete admin_product_path(@product)
    assert_response :forbidden
    assert Product.exists?(@product.id)
  end

  private

  def create_branch(company)
    Branch.create!(company: company, title: "지점", branch_setting_attributes: {
      use_unique_number: true, use_product_category: true,
      branch_setting_user_type_attributes: { user_type_id: 1 },
      branch_setting_payments_attributes: [{ payment_id: 1 }]
    })
  end

  def create_user(email, branch = @branch)
    User.create!(email: email, branch: branch, name: "회원", password: "a12345")
  end

  def create_product(title)
    Product.create!(branch: @branch, product_category: @category, title: title, price: 4000)
  end

  def create_order(user, branch = @branch)
    user = create_user("m#{branch.id}@example.com", branch) unless user.branch_id == branch.id
    product = branch == @branch ? @product : Product.create!(branch: branch, title: "차", price: 4000)
    Order.create!(user: user, branch: branch, price: 4000, payment: 4000, order_products_attributes: [{ product_id: product.id, quantity: 1, price: 4000 }])
  end
end
