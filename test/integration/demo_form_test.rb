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
    UserAdmin.create!(user: @owner, role_id: 1)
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
    assert_select "#sns-login"
    assert_select "#no-sns-id"
    assert_select "#no-sns-login[style*='display:none']"

    post user_session_path, params: { user: { email: email, password: password } }
    assert_redirected_to new_order_path
    assert_nil session[:branch_id]

    # 공개된 계정이므로 수정하거나 탈퇴할 수 없다
    assert_no_difference("User.count") { delete user_registration_path }
    assert_redirected_to new_order_path
  end

  test "email form stays open after a failed login" do
    post user_session_path, params: { user: { email: @member.email, password: "wrong" } }
    assert_response :unprocessable_content
    assert_select "#no-sns-login[style]", 0
    assert_select "[data-reveal-target=hide][style*='display:none'] #sns-login"
  end

  test "home button signs in as the demo member without more settings" do
    previous = Rails.configuration.x.demo_user_email
    Rails.configuration.x.demo_user_email = nil
    ENV["DEMO"] = "true"
    get root_path
    assert_select ".intro-actions form[action=?]", demo_session_path
    post demo_session_path
    assert_redirected_to new_order_path

    ENV["DEMO"] = "false"
    assert_nil User.demo
  ensure
    Rails.configuration.x.demo_user_email = previous
  end

  test "submitting the filled admin form opens the admin page" do
    ENV["DEMO"] = "true"
    email, password = form_values(:admin)
    post admin_session_path, params: { admin: { email: email, password: password } }
    assert_redirected_to admin_admin_root_path
    assert_equal @branch.id, session[:branch_id]
    follow_redirect!
    assert_response :success
  end

  test "header shows the service name until login" do
    [new_user_session_path, new_admin_session_path, new_user_registration_path].each do |path|
      get path
      assert_select ".site-header__title", "제대로웹 주문"
    end
    post user_session_path, params: { user: { email: @member.email, password: "a12345" } }
    get root_path
    assert_select ".site-header__title", "지점"
  end

  test "login pages have one ad above the form" do
    [new_user_session_path, new_admin_session_path].each do |path|
      get path
      assert_select "#sl_ad", 1
      assert_select ".login-box #sl_ad", 0
    end
  end

  test "admin login refuses members and wrong passwords" do
    [[@member.email, "a12345"], [@owner.email, "wrong"], ["none@example.com", "a12345"]].each do |email, password|
      post admin_session_path, params: { admin: { email: email, password: password } }
      assert_response :unprocessable_entity
      assert_select "input[name='admin[email]'][value=?]", email
      assert_nil session[:branch_id]
    end
    post admin_session_path
    assert_response :unprocessable_entity
  end

  test "demo pages promote the free program in every language" do
    pages = { root_path => nil, faqs_path => ".faq", manual_path => ".manual", new_user_session_path => ".login", new_user_registration_path => ".signup" }
    ENV["DEMO"] = "true"
    I18n.available_locales.each do |locale|
      pages.each do |path, page|
        get path, params: { locale: locale }
        assert_response :success
        assert_seo "seo.demo#{page}", locale
        assert_select "h1", 1 unless page.in?([".login", ".signup"])
        assert_no_match(/translation[ _]missing/i, response.body)
        assert_select ".site-nav a", 5
        assert_select ".site-header__title", I18n.t(:title, locale: locale)
      end
    end
  end

  test "home, faq and manual exist only in demo mode" do
    get root_path
    assert_redirected_to new_user_session_path
    [faqs_path, manual_path].each { |path| get path; assert_response :not_found }

    I18n.available_locales.each do |locale|
      { new_user_session_path => nil, new_user_registration_path => ".signup" }.each do |path, page|
        get path, params: { locale: locale }
        assert_seo "seo#{page}", locale
        assert_select ".site-nav, script[type='application/ld+json']", 0
      end
    end
  end

  test "demo keeps the order screen apart from the home page" do
    ENV["DEMO"] = "true"
    email, password = form_values(:user)
    post user_session_path, params: { user: { email: email, password: password } }
    follow_redirect!
    assert_select "#order_form"
    assert_select ".site-nav, #mobile-back", 0

    # 로그인하면 안내 화면 대신 주문 화면이 첫 화면이다
    get root_path
    assert_redirected_to new_order_path

    # 주문이 끝나면 안내 화면이 아니라 주문 화면으로 돌아간다
    product = Product.create!(branch: @branch, title: "라떼", price: 2000)
    order = Order.create!(branch: @branch, user: @member, transaction_date: Date.current,
                          order_products_attributes: [{ product_id: product.id, price: 2000, quantity: 1 }])
    get order_path(order)
    assert_select "#complete-order[data-redirect-timer-url-value=?]", new_order_path

    ENV["DEMO"] = "false"
    get order_path(order)
    assert_select "#complete-order[data-redirect-timer-url-value=?]", root_path
  end

  test "category and page links keep showing products" do
    categories = %w[커피 음료].map { |title| ProductCategory.create!(branch: @branch, title: title) }
    11.times { |i| Product.create!(branch: @branch, product_category: categories.last, title: "음료#{i}", price: 2000) }
    post user_session_path, params: { user: { email: @member.email, password: "a12345" } }

    %w[true false].each do |demo|
      ENV["DEMO"] = demo
      get(demo == "true" ? new_order_path : root_path)
      get css_select(".product-category-link").last["href"]
      assert_select "turbo-frame#order-products .product-card", 10
      get css_select("turbo-frame#order-products .page-link[rel=next]").first["href"]
      assert_select "turbo-frame#order-products .product-card", 1
    end
  end

  test "every page has the ad right below the header" do
    ENV["DEMO"] = "true"
    [root_path, manual_path, faqs_path, new_order_path].each do |path|
      post user_session_path, params: { user: { email: @member.email, password: "a12345" } } if path == new_order_path
      get path
      assert_select "#sl_ad", 1
      assert_select ".sub-main > .row:first-child > #sl_ad", 1
    end
  end

  test "structured data matches the page" do
    ENV["DEMO"] = "true"
    get root_path
    data = json_ld
    assert_equal ["SoftwareApplication", "0"], [data["@type"], data["offers"]["price"]]
    assert_equal data["featureList"], I18n.t("intro.features").values.pluck(:title)

    get faqs_path
    assert_equal json_ld["mainEntity"].map { |faq| [faq["name"], faq["acceptedAnswer"]["text"]] },
                 css_select(".faq-list details").map { |faq| [faq.css("summary").first.children.first.text, faq.css("p").text] }
  end

  test "manual contents link to every step" do
    ENV["DEMO"] = "true"
    I18n.available_locales.each { |locale| assert_equal ManualsController::STEPS.keys, I18n.t("manual.steps", locale: locale).keys }
    get manual_path
    assert_equal css_select(".manual-section").map { |step| "##{step['id']}" }, css_select(".manual-toc a").pluck("href")
  end

  test "only the password page is hidden from search engines" do
    get new_user_password_path
    assert_select "meta[name=robots][content*=noindex]"
    get new_user_session_path
    assert_select "meta[name=robots]", 0
  end

  private

  def json_ld
    JSON.parse(css_select("script[type='application/ld+json']").first.text)
  end

  def assert_seo(key, locale)
    title, description = %w[title description].map { |field| I18n.t("#{key}.#{field}", locale: locale, raise: true) }
    assert_select "title", text: title
    assert_select "meta[name=description][content=?]", description
    assert_select "meta[property='og:title'][content=?]", title
  end

  def form_values(type)
    get "/#{type}s/login"
    assert_response :success
    %w[email password].map { |field| css_select("input[name='#{type}[#{field}]']").first["value"] }
  end

  def create_user(email)
    User.create!(email: email, branch: @branch, name: "회원", password: "a12345", password_confirmation: "a12345")
  end
end
