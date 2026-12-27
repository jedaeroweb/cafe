require "test_helper"

# 관리자 화면을 모든 언어로 열어 번역이 빠지거나 한국어가 섞여 나오지 않는지 본다
class AdminTranslationTest < ActionDispatch::IntegrationTest
  setup do
    # 화면에 나온 한국어가 번역 문제인지 알 수 있게 데이터는 모두 영문으로 만든다
    Payment.create!(id: 1, title: "Cash")
    Payment.create!(id: Payment::POINT, title: "Points")
    UserType.create!(id: 3, title: "Everyone")
    Role.create!(id: 1, title: "Owner", role: "super_administrator")
    @branch = create_branch("Main")
    @other_branch = create_branch("Second")
    @category = ProductCategory.create!(branch: @branch, title: "Drinks")
    ProductCategory.create!(branch: @branch, title: "Empty")
    @product = Product.create!(branch: @branch, product_category: @category, title: "Latte", price: 4000)
    @group = Group.create!(branch: @branch, title: "Regulars")
    @admin = User.create!(email: "owner@example.com", branch: @branch, name: "Owner", password: "a12345")
    UserAdmin.create!(user: @admin, role_id: 1)
    @member = User.create!(email: "member@example.com", branch: @branch, name: "Member", password: "a12345")
    @point = Point.create!(user_point: UserPoint.create!(user: @member), point: 100)
    @order = Order.create!(branch: @branch, user: @member, transaction_date: Date.current, price: 4000, discount: 0, payment: 4000,
                           order_products_attributes: [{ product_id: @product.id, quantity: 1, price: 4000 }])
    OrderPayment.create!(order: @order, payment_id: 1)
    post user_session_path, params: { user: { email: @admin.email, password: "a12345" } }
    # 한국어로 나온 로그인 알림을 먼저 비운다
    get admin_products_path
  end

  I18n.available_locales.each do |locale|
    test "shows every admin page in #{locale}" do
      pages.each do |path|
        get path, params: { locale: locale }
        assert_response :success, path
        assert_translated locale, path
      end
    end

    test "shows validation errors and notices in #{locale}" do
      get admin_orders_path(locale: locale)

      {
        admin_products_path => { product: { title: "", price: "" } },
        admin_product_categories_path => { product_category: { title: "" } },
        admin_branches_path => { branch: { title: "" } },
        admin_users_path => { user: { name: "", email: "x", password: "1" } }
      }.each do |path, params|
        post path, params: params
        assert_response :unprocessable_content, path
        assert_select ".alert-danger li"
        assert_translated locale, path
      end

      patch admin_order_path(@order), params: { order: { payment: -1, transaction_date: "" } }
      assert_response :unprocessable_content
      assert_translated locale, "order update"

      errors = [Point.new(point: 0), Order.new(payment: -1), Group.new, ProductPicture.new].flat_map do |record|
        I18n.with_locale(locale) { record.tap(&:validate).errors.full_messages }
      end
      assert_no_match(/translation missing/i, errors.join("\n"))
      assert_no_match(/\p{Hangul}/, errors.join("\n")) unless locale == :ko

      patch admin_group_path(@group), params: { group: { title: "VIP" } }
      assert_equal I18n.t(:message_saved, locale: locale), flash[:notice]
      delete admin_group_path(@group)
      assert_equal I18n.t(:message_deleted, locale: locale), flash[:notice]
      delete admin_order_path(@order)
      assert_equal I18n.t(:message_deleted, locale: locale), flash[:notice]
    end
  end

  test "shows deletion notices on the lists" do
    { admin_points_path => admin_point_path(@point), admin_orders_path => admin_order_path(@order), admin_groups_path => admin_group_path(@group) }.each do |list, record|
      delete record
      assert_redirected_to list
      follow_redirect!
      assert_select "#message-notice", I18n.t(:message_deleted)
    end
  end

  test "shows member account pages in every language" do
    I18n.available_locales.each do |locale|
      get edit_user_registration_path(locale: locale)
      assert_response :success
      assert_translated locale, "account"

      put user_registration_path, params: { user: { name: "Owner", email: @admin.email, current_password: "wrong" } }
      assert_response :unprocessable_content
      assert_translated locale, "account error"
    end

    delete destroy_user_session_path
    get new_user_session_path
    token = @member.password_reset_token
    I18n.available_locales.each do |locale|
      [new_user_session_path, new_user_registration_path, new_user_password_path, edit_user_password_path(token: token)].each do |path|
        get path, params: { locale: locale, token: token }
        assert_response :success, path
        assert_translated locale, path
      end
    end
  end

  test "shows prices in won in every language" do
    I18n.available_locales.each do |locale|
      [admin_orders_path, admin_order_path(@order), admin_products_path, admin_product_path(@product)].each do |path|
        get path, params: { locale: locale }
        assert_includes response.body, "₩4,000", "#{locale} #{path}"
      end
    end
  end

  private

  def pages
    records = { orders: @order, products: @product, product_categories: @category, users: @member, groups: @group,
                points: @point, admins: @admin, branches: @branch }
    pages = records.flat_map do |name, record|
      base = "/admin/#{name}"
      [base, "#{base}/new", "#{base}/#{record.id}", "#{base}/#{record.id}/edit"]
    end
    # 비어 있는 목록, 다른 지점 화면, 로그인 화면
    pages + [admin_orders_path(min_payment: 999_999), admin_points_path(user_id: @admin.id), admin_branch_path(@other_branch),
             product_path(@product, popup: true), new_admin_session_path]
  end

  def assert_translated(locale, path)
    # t() 는 빠진 번역을 화면에는 span 으로, 속성에는 문구로 남긴다
    assert_no_match(/translation[ _]missing/i, response.body, "#{locale} #{path}")
    return if locale == :ko

    # 언어 선택기의 '한국어' 는 모든 언어에서 그대로 쓴다
    korean = response.body.gsub("한국어", "").lines.grep(/\p{Hangul}/).map(&:strip)
    assert_empty korean, "#{locale} #{path}"
  end

  def create_branch(title)
    @company ||= Company.create!(title: "Company")
    Branch.create!(company: @company, title: title, branch_setting_attributes: {
      use_unique_number: true, use_product_category: true, use_group: true,
      branch_setting_user_type_attributes: { user_type_id: 3 },
      branch_setting_payments_attributes: [{ payment_id: 1 }, { payment_id: Payment::POINT }]
    })
  end
end
