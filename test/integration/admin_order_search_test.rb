require "test_helper"

class AdminOrderSearchTest < ActionDispatch::IntegrationTest
  setup do
    { 1 => "현금결제", 2 => "카드결제", 3 => "포인트결제", 4 => "추후청구" }.each { |id, title| Payment.create!(id: id, title: title) }
    UserType.create!(id: 1, title: "익명사용자만 사용")
    Role.create!(id: 1, title: "전체관리자", role: "super_administrator")
    @branch = Branch.create!(company: Company.create!(title: "회사"), title: "본점", branch_setting_attributes: {
      use_unique_number: true, branch_setting_user_type_attributes: { user_type_id: 1 },
      branch_setting_payments_attributes: [{ payment_id: 1 }, { payment_id: 2 }]
    })
    @owner = User.create!(email: "owner@example.com", branch: @branch, name: "주인", password: "a12345")
    UserAdmin.create!(user: @owner, role_id: 1)
    post user_session_path, params: { user: { email: @owner.email, password: "a12345" } }

    @category = ProductCategory.create!(branch: @branch, title: "커피")
    @latte, @vanilla = %w[라떼 모카].map { |title| Product.create!(branch: @branch, product_category: @category, title: title, price: 1000) }
    @tea = Product.create!(branch: @branch, title: "녹차", price: 1000, enable: false)
    @cash = create_order(4000, 1, [@latte, @vanilla], "2026-01-10")
    @card = create_order(9000, 2, [@vanilla], "2026-02-10")
    @later = create_order(15_000, 4, [@tea], "2026-02-20")
  end

  test "filters by payment method, product and amount" do
    {
      {} => [@later, @card, @cash],
      { payment_id: 2 } => [@card],
      { product_id: @vanilla.id } => [@card, @cash],
      { product_id: @latte.id } => [@cash],
      { product_id: @tea.id } => [@later],
      { product_id: 0 } => [],
      { min_payment: 9000 } => [@later, @card],
      { max_payment: 9000 } => [@card, @cash],
      { min_payment: "5,000", max_payment: 10_000 } => [@card],
      { product_id: @vanilla.id, payment_id: 1, max_payment: 5000 } => [@cash],
      { product_id: @vanilla.id, start_date: "2026-02-01" } => [@card],
      { start_date: "잘못", min_payment: "abc" } => [@later, @card, @cash]
    }.each { |search, orders| assert_equal orders.map(&:id), found(search), search.inspect }
  end

  test "keeps the search in the form and between pages" do
    get admin_orders_path(payment_id: 2, product_id: @vanilla.id, min_payment: 100, max_payment: 9000)
    assert_select "#payment_id option[selected][value='2']"
    assert_select "#product_id optgroup[label='커피'] option[selected][value='#{@vanilla.id}']", 1
    assert_select "#min_payment[value='100']"
    assert_select "#max_payment[value='9000']"
    assert_select ".search-card__buttons a[href='#{admin_orders_path}']", 1
    assert_select "[data-controller=order-feed]", 0

    get admin_orders_path(product_id: @vanilla.id, per_page: 1)
    assert_select ".pagination a[href*='product_id']"

    get admin_orders_path
    assert_select ".search-card__buttons a", 0
    assert_select "[data-controller=order-feed]", 1
    assert_equal ["", @tea.id.to_s], css_select("#product_id > option").map { |option| option["value"] }
    # 지점에서 쓰는 것(1, 2)과 지난 주문에 있는 것(4)
    assert_equal ["", "1", "2", "4"], css_select("#payment_id option").map { |option| option["value"] }
  end

  test "search panel is open until it is closed" do
    get admin_orders_path
    assert_select "details.search-panel[open]", 1
    assert_select ".search-panel__toggle .tag", 0

    cookies[:order_search] = "closed"
    get admin_orders_path(min_payment: 1, max_payment: 9, payment_id: 1)
    assert_select "details.search-panel:not([open])", 1
    assert_select ".search-panel__toggle .tag", "조건 2개"
  end

  test "edits the payment amount" do
    get edit_admin_order_path(@cash)
    assert_select "input[name='order[payment]'][value='4000']"
    assert_select "input[name*='[price]']", 0

    line = @cash.order_products.first
    patch admin_order_path(@cash), params: { order: { payment: 3500, transaction_date: "2026-01-11", order_products_attributes: { "0" => { id: line.id, quantity: 2 } } } }
    assert_redirected_to admin_order_path(@cash)
    @cash.reload
    assert_equal [3500, 2, Date.new(2026, 1, 11)], [@cash.payment, line.reload.quantity, @cash.transaction_date]
    assert_equal [@cash.id], found(max_payment: 3500)

    ["", "-1", "abc", "99999999999"].each do |value|
      patch admin_order_path(@cash), params: { order: { payment: value, order_products_attributes: { "0" => { id: line.id, quantity: 7 } } } }
      assert_response :unprocessable_content, value
      assert_select ".alert-danger li", /결제액/
      assert_select "input[name$='[quantity]'][value='7']"
    end
    assert_equal [3500, 2], [@cash.reload.payment, line.reload.quantity]
  end

  private

  def found(search)
    get admin_orders_path(search)
    assert_response :success
    css_select("#orders-table tbody tr td:first-child:not([colspan])").map { |cell| cell.text.to_i }
  end

  def create_order(amount, payment_id, products, date)
    order = Order.create!(user: @owner, branch: @branch, price: amount, payment: amount, transaction_date: date,
                          order_products_attributes: products.map { |product| { product_id: product.id, quantity: 1 } })
    OrderPayment.create!(order: order, payment_id: payment_id)
    order
  end
end
