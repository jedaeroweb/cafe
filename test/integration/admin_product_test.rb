require "test_helper"

class AdminProductTest < ActionDispatch::IntegrationTest
  setup do
    # 개발용 public/uploads 를 건드리지 않게 임시 폴더에 올린다
    @upload_root = Dir.mktmpdir
    @original_root = ProductPictureUploader.root
    ProductPictureUploader.root = @upload_root

    Payment.create!(id: 1, title: "현금결제")
    UserType.create!(id: 1, title: "익명사용자만 사용")
    Role.create!(id: 1, title: "전체관리자", role: "super_administrator")
    @branch = create_branch("지점")
    @category = ProductCategory.create!(branch: @branch, title: "음료")
    @product = Product.create!(branch: @branch, product_category: @category, title: "라떼", price: 4000)
    user = User.create!(email: "owner@example.com", branch: @branch, name: "점주", password: "a12345")
    UserAdmin.create!(user: user, role_id: 1)
    post user_session_path, params: { user: { email: user.email, password: "a12345" } }
  end

  teardown do
    ProductPictureUploader.root = @original_root
    FileUtils.remove_entry(@upload_root)
  end

  test "edits a product with formatted content" do
    get edit_admin_product_path(@product)
    assert_response :success
    assert_select "trix-editor"
    assert_select "[name='product[order_no]']", 0
    assert_select "input[type=checkbox][name='product[enable]'][checked]"
    assert_select "input[type=file][name='product[product_pictures_attributes][0][picture]']"

    patch admin_product_path(@product), params: { product: {
      title: "바닐라 라떼", price: 4500, enable: "0", content: "<div><strong>진한</strong> 우유<script>alert(1)</script></div>"
    } }
    assert_redirected_to admin_product_path(@product)
    @product.reload
    assert_equal ["바닐라 라떼", 4500, false], [@product.title, @product.price, @product.enable]

    get admin_product_path(@product)
    assert_select "#product-content .trix-content strong", "진한"
    assert_select "#product-content script", 0

    get product_path(@product, popup: true)
    assert_select ".modal-body .trix-content strong", "진한"
  end

  test "adds and removes pictures" do
    picture = fixture_file_upload(Rails.root.join("app/assets/images/btn_google.png"), "image/png")
    patch admin_product_path(@product), params: { product: { title: "라떼", product_pictures_attributes: { "0" => { picture: picture } } } }
    assert_redirected_to admin_product_path(@product)
    assert_equal 1, @product.reload.product_pictures_count

    get edit_admin_product_path(@product)
    assert_select ".picture-list__item img", 1
    id = @product.product_pictures.first.id
    patch admin_product_path(@product), params: { product: { product_pictures_attributes: { "0" => { id: id, _destroy: "1" } } } }
    assert_equal 0, @product.reload.product_pictures_count
  end

  test "creates a product and shows errors" do
    get new_admin_product_path(product_category_id: @category.id)
    assert_response :success

    assert_no_difference("Product.count") { post admin_products_path, params: { product: { title: "", price: 1000 } } }
    assert_response :unprocessable_content
    assert_select ".alert-danger"

    assert_difference("Product.count") do
      post admin_products_path, params: { product: { title: "모카", price: 5000, product_category_id: @category.id, content: "<div>초콜릿</div>" } }
    end
    assert_redirected_to admin_products_path
    assert_equal "초콜릿", Product.order(:id).last.content.to_plain_text
  end

  test "sorts products within a category" do
    first, second, third = @product, *%w[모카 차이].map { |title| Product.create!(branch: @branch, product_category: @category, title: title, price: 1) }
    titles = -> { get admin_products_path(per_page: 2); css_select("tbody tr td:nth-child(3)").map { |td| td.text.strip } }
    assert_equal %w[차이 모카], titles.call
    assert_select "tr[data-id] .sort-handle", 2

    # 첫 쪽의 두 개만 바꿔도 둘째 쪽 상품은 자리를 지킨다
    patch sort_admin_products_path, params: { ids: [second.id, third.id] }, as: :json
    assert_response :no_content
    assert_equal [second, third, first], @category.products.ordered.to_a
    assert_equal [1, 2, 3], @category.products.ordered.map(&:order_no)
    assert_equal %w[모카 차이], titles.call

    # 주문 화면도 같은 순서로 나온다
    get new_order_path
    assert_equal %w[모카 차이 라떼], css_select(".product-card__title").map { |title| title.text.strip }

    # 새 상품은 맨 앞에 온다
    newest = Product.create!(branch: @branch, product_category: @category, title: "신상", price: 1)
    assert_equal newest, @category.products.ordered.first
  end

  test "refuses to sort products of another branch or without permission" do
    other = Product.create!(branch: create_branch("다른 지점"), title: "남의 상품", price: 1)
    [[@product.id, other.id], [@product.id, @product.id], []].each do |ids|
      patch sort_admin_products_path, params: { ids: ids }, as: :json
      assert_response :unprocessable_content
    end
    assert_equal [0, 0], [@product.reload.order_no, other.reload.order_no]

    Role.create!(id: 5, title: "부운영자", role: "sub_operator")
    UserAdmin.last.update!(role_id: 5)
    patch sort_admin_products_path, params: { ids: [@product.id] }, as: :json
    assert_response :forbidden
  end

  test "manages and sorts product categories" do
    get new_admin_product_category_path
    assert_select "[name='product_category[order_no]']", 0
    post admin_product_categories_path, params: { product_category: { title: "", enable: "1" } }
    assert_response :unprocessable_content
    post admin_product_categories_path, params: { product_category: { title: "디저트", enable: "1" } }
    assert_redirected_to admin_product_categories_path
    dessert = ProductCategory.order(:id).last
    assert_equal [@category, dessert], ProductCategory.where(branch: @branch).ordered.to_a

    patch sort_admin_product_categories_path, params: { ids: [dessert.id, @category.id] }, as: :json
    assert_response :no_content
    get admin_product_categories_path
    assert_equal %w[디저트 음료], css_select("tbody tr td:nth-child(3)").map { |td| td.text.strip }
    get new_order_path
    assert_match(/디저트.*음료/m, response.body)

    other = ProductCategory.create!(branch: create_branch("다른 지점"), title: "남의 분류")
    get edit_admin_product_category_path(other)
    assert_response :not_found
    patch sort_admin_product_categories_path, params: { ids: [dessert.id, other.id] }, as: :json
    assert_response :unprocessable_content
  end

  test "switches display from the lists" do
    [[@product, toggle_enable_admin_product_path(@product)], [@category, toggle_enable_admin_product_category_path(@category)]].each do |record, path|
      patch path, params: { enable: false }, as: :json
      assert_response :no_content
      assert_not record.reload.enable
    end
    get new_order_path
    assert_select ".product-card__title", 0

    # 숨긴 분류의 상품을 수정해도 분류가 그대로 남는다
    ProductCategory.create!(branch: @branch, title: "디저트")
    get edit_admin_product_path(@product)
    assert_select "select option[selected]", "음료"

    other = Product.create!(branch: create_branch("다른 지점"), title: "남의 상품", price: 1)
    patch toggle_enable_admin_product_path(other), params: { enable: false }, as: :json
    assert_response :not_found

    Role.create!(id: 5, title: "부운영자", role: "sub_operator")
    UserAdmin.last.update!(role_id: 5)
    patch toggle_enable_admin_product_path(@product), params: { enable: true }, as: :json
    assert_response :forbidden
    get admin_products_path(product_category_id: @category.id)
    assert_select "input[role=switch][disabled]", 1
  end

  test "switches members and admins from the lists" do
    member = User.create!(email: "member@example.com", branch: @branch, name: "회원", password: "a12345")
    admin = User.create!(email: "staff@example.com", branch: @branch, name: "직원", password: "a12345")
    UserAdmin.create!(user: admin, role_id: 1)
    [[member, toggle_enable_admin_user_path(member), admin_users_path], [admin, toggle_enable_admin_admin_path(admin), admin_admins_path]].each do |record, path, list|
      patch path, params: { enable: false }, as: :json
      assert_response :no_content
      assert_not record.reload.enable

      # 끈 뒤에도 목록에 남아 다시 켤 수 있다
      get list
      assert_select "label[for=?]", "display_#{record.model_name.param_key}_#{record.id}", "사용안함"
      patch path, params: { enable: true }, as: :json
      assert record.reload.enable
    end

    get admin_users_path
    assert_select "td", { text: %r{/admin/users/}, count: 0 }

    other = User.create!(email: "other@example.com", branch: create_branch("다른 지점"), name: "남", password: "a12345")
    patch toggle_enable_admin_user_path(other), params: { enable: false }, as: :json
    assert_response :not_found
    assert other.reload.enable
  end

  test "shows product and category details" do
    get admin_product_path(@product)
    assert_select ".page-head__title", "라떼"
    assert_select "a[href=?]", admin_product_category_path(@category), "음료"
    assert_select ".detail__picture--empty"
    get admin_product_category_path(@category)
    assert_select ".detail__products a[href=?]", admin_product_path(@product), /라떼/

    @product.update!(product_category: nil)
    get admin_product_path(@product)
    assert_response :success

    Role.create!(id: 5, title: "부운영자", role: "sub_operator")
    UserAdmin.last.update!(role_id: 5)
    get admin_product_path(@product)
    assert_select ".detail-head__actions a", 0
  end

  test "filters orders by period" do
    get admin_orders_path
    assert_response :success
    assert_select "input[name=date_p][checked][value=all]", 1

    get admin_orders_path(date_p: "7", start_date: 7.days.ago.to_date, end_date: Date.current)
    assert_select "input[name=date_p][checked][value='7']", 1

    get admin_orders_path(start_date: "2026-01-01", end_date: "2026-01-31")
    assert_select "input[name=date_p][checked]", 0
    assert_select "#start_date[value='2026-01-01']"
  end

  test "does not open products of another branch" do
    other = Product.create!(branch: create_branch("다른 지점"), title: "남의 상품", price: 1)
    get edit_admin_product_path(other)
    assert_response :not_found
    patch admin_product_path(other), params: { product: { title: "x" } }
    assert_response :not_found
    assert_equal "남의 상품", other.reload.title
  end

  private

  def create_branch(title)
    Branch.create!(company: Company.create!(title: "회사"), title: title, branch_setting_attributes: {
      use_unique_number: true, use_product_category: true,
      branch_setting_user_type_attributes: { user_type_id: 1 },
      branch_setting_payments_attributes: [{ payment_id: 1 }]
    })
  end
end
