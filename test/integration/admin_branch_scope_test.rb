require "test_helper"

# 다른 매장의 정보는 주소의 번호를 바꿔도 보거나 고칠 수 없다
class AdminBranchScopeTest < ActionDispatch::IntegrationTest
  include ActionCable::TestHelper

  setup do
    Payment.create!(id: 1, title: "현금결제")
    UserType.create!(id: 1, title: "익명사용자만 사용")
    Role.create!(id: 1, title: "전체관리자", role: "super_administrator")
    @mine = create_shop("mine")
    @other = create_shop("other")
    post user_session_path, params: { user: { email: @mine[:owner].email, password: "a12345" } }
  end

  test "opens own records only" do
    %i[admin user order point group].each do |name|
      get public_send(:"admin_#{name}_path", @mine[name])
      assert_response :success, name
      get public_send(:"edit_admin_#{name}_path", @mine[name])
      assert_response :success, name

      path = public_send(:"admin_#{name}_path", @other[name])
      get path
      assert_response :not_found, name
      get public_send(:"edit_admin_#{name}_path", @other[name])
      assert_response :not_found, name
      patch path, params: { name => { enable: false } }
      assert_response :not_found, name
      delete path
      assert_response :not_found, name
      assert @other[name].class.exists?(@other[name].id)
    end

    [order_path(@other[:order]), product_path(@other[:product], popup: true),
     admin_products_path(product_category_id: @other[:category].id),
     products_path(product_category_id: @other[:category].id)].each do |path|
      get path
      assert_response :not_found, path
    end
    get order_path(@mine[:order])
    assert_response :success
  end

  test "opens own profile after switching branch" do
    second = create_branch(@mine[:branch].company)
    get admin_branch_switch_path(second)
    get edit_admin_admin_path(@mine[:admin])
    assert_response :success
    patch admin_admin_path(@mine[:admin]), params: { user: { name: "새 이름" } }
    assert_equal ["새 이름", @mine[:branch]], @mine[:admin].reload.then { |user| [user.name, user.branch] }
    get admin_order_path(@mine[:order])
    assert_response :not_found
  end

  test "cannot attach members or products of another shop" do
    patch admin_order_path(@mine[:order]), params: { order: { user_id: @other[:member].id } }
    assert_equal @mine[:member].id, @mine[:order].reload.user_id

    line = @mine[:order].order_products.first
    patch admin_order_path(@mine[:order]), params: { order: { order_products_attributes: { "0" => { id: line.id, product_id: @other[:product].id } } } }
    assert_equal @mine[:product].id, line.reload.product_id

    patch admin_product_path(@mine[:product]), params: { product: { product_category_id: @other[:category].id } }
    assert_equal @mine[:category].id, @mine[:product].reload.product_category_id

    patch admin_order_path(@mine[:order]), params: { order: { transaction_date: "2026-01-02" } }
    assert_equal Date.new(2026, 1, 2), @mine[:order].reload.transaction_date
  end

  test "adds, changes and removes points" do
    member = @mine[:member]
    balance = -> { UserPoint.where(user: member).pluck(:point) }
    get new_admin_point_path(user_id: member.id)
    assert_select "select[name='point[user_id]'] option[selected]", member.name
    assert_select "option[value='#{@other[:member].id}']", 0

    post admin_points_path, params: { point: { user_id: member.id, point: 500 } }
    added = Point.last
    assert_redirected_to admin_point_path(added)
    assert_equal [600], balance.call

    get admin_points_path
    assert_response :success
    patch admin_point_path(added), params: { point: { point: 300 } }
    assert_equal [400], balance.call
    delete admin_point_path(added)
    assert_equal [100], balance.call
    assert Point.exists?(@mine[:point].id)

    assert_no_difference "Point.count" do
      [{ user_id: @other[:member].id, point: 5 }, { user_id: member.id, point: "" }, { user_id: member.id, point: 0 }].each do |values|
        post admin_points_path, params: { point: values }
        assert_response :unprocessable_content
      end
    end
  end

  test "new orders are announced to their own shop" do
    assert_broadcasts(Admin::OrdersChannel.stream_name_for(@other[:branch].id), 0) do
      assert_broadcasts(Admin::OrdersChannel.stream_name_for(@mine[:branch].id), 1) do
        post orders_path, params: { payment_method: 1, order: { price: 0, discount: 0, payment: 0, order_products_attributes: { "0" => { product_id: @mine[:product].id, quantity: 1 } } } }
      end
    end
  end

  private

  def create_branch(company)
    Branch.create!(company: company, title: "지점", branch_setting_attributes: {
      use_unique_number: true, use_product_category: true,
      branch_setting_user_type_attributes: { user_type_id: 1 },
      branch_setting_payments_attributes: [{ payment_id: 1 }]
    })
  end

  def create_shop(name)
    branch = create_branch(Company.create!(title: name))
    owner, member = %w[owner member].map { |role| User.create!(email: "#{role}@#{name}.com", branch: branch, name: "#{name} #{role}", password: "a12345") }
    UserAdmin.create!(user: owner, role_id: 1)
    category = ProductCategory.create!(branch: branch, title: "음료")
    product = Product.create!(branch: branch, product_category: category, title: "라떼", price: 4000)
    order = Order.create!(user: member, branch: branch, price: 4000, payment: 4000, order_products_attributes: [{ product_id: product.id, quantity: 1, price: 4000 }])
    point = Point.create!(user_point: UserPoint.create!(user: member), point: 100)
    { branch: branch, owner: owner, member: member, user: member, admin: owner, category: category, product: product, order: order, point: point, group: Group.create!(branch: branch, title: name) }
  end
end
