require "test_helper"

class TurnstileTest < ActionDispatch::IntegrationTest
  KEYS = %w[TURNSTILE_SITE_KEY TURNSTILE_SECRET_KEY].freeze
  PARAMS = { title: "새 매장", user: { name: "점주", email: "new@example.com", password: "a12345", password_confirmation: "a12345" } }.freeze

  setup do
    @env = ENV.to_h.slice(*KEYS)
    ENV.update("TURNSTILE_SITE_KEY" => "site-key", "TURNSTILE_SECRET_KEY" => "secret-key")
    Payment.create!(id: 1, title: "현금결제")
    Payment.create!(id: 2, title: "카드결제")
    UserType.create!(id: 1, title: "익명사용자만 사용")
    Role.create!(id: 1, title: "전체관리자", role: "super_administrator")
  end

  teardown { KEYS.each { |key| ENV[key] = @env[key] } }

  test "widget is shown only when configured" do
    get new_user_registration_path
    assert_select "#turnstile-container[data-sitekey='site-key']"
    assert_select "#signup-submit[disabled]"

    ENV["TURNSTILE_SITE_KEY"] = ""
    get new_user_registration_path
    assert_response :success
    assert_select "#turnstile-container", 0
    assert_select "#signup-submit:not([disabled])"
  end

  test "sign up without a token is refused" do
    assert_refused(PARAMS)
  end

  test "sign up is refused when cloudflare refuses or cannot be reached" do
    [-> { { success: false, "error-codes": ["invalid-input-response"] }.to_json }, -> { "<html>" }, -> { raise Net::OpenTimeout }].each do |answer|
      with_cloudflare(answer) { assert_refused(PARAMS.merge("cf-turnstile-response" => "token")) }
    end
  end

  test "sign up succeeds when cloudflare accepts the token" do
    sent = with_cloudflare(-> { { success: true }.to_json }) do
      assert_difference(["User.count", "Company.count"]) do
        post user_registration_path, params: PARAMS.merge("cf-turnstile-response" => "token")
      end
    end
    assert_redirected_to root_path
    assert_equal ["secret-key", "token"], URI.decode_www_form(sent.first).to_h.values_at("secret", "response")
  end

  private

  def assert_refused(params)
    assert_no_difference(["User.count", "Company.count"]) { post user_registration_path, params: params }
    assert_response :unprocessable_content
    assert_match I18n.t("auth.robot_blocked"), response.body
  end

  # Cloudflare 에 실제로 요청하지 않고 정해 둔 응답을 돌려준다. 보낸 내용을 반환한다
  def with_cloudflare(answer)
    sent = []
    http = Object.new
    http.define_singleton_method(:post) { |_path, body, _headers| sent << body; Struct.new(:body).new(answer.call) }
    original = Net::HTTP.method(:start)
    Net::HTTP.define_singleton_method(:start) { |*_args, **_options, &block| block.call(http) }
    yield
    sent
  ensure
    Net::HTTP.define_singleton_method(:start, original)
  end
end
