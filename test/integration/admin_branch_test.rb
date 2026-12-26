require "test_helper"

class AdminBranchTest < ActionDispatch::IntegrationTest
  setup do
    { 1 => "현금결제", 2 => "카드결제", 3 => "포인트결제" }.each { |id, title| Payment.create!(id: id, title: title) }
    (1..3).each { |id| UserType.create!(id: id, title: "형태#{id}") }
    Role.create!(id: 1, title: "전체관리자", role: "super_administrator")
    @branch = Branch.create!(company: Company.create!(title: "회사"), title: "본점", branch_setting_attributes: {
      use_unique_number: true, branch_setting_user_type_attributes: { user_type_id: 1 },
      branch_setting_payments_attributes: [{ payment_id: 1 }, { payment_id: 3 }]
    })
    owner = User.create!(email: "owner@example.com", branch: @branch, name: "주인", password: "a12345")
    UserAdmin.create!(user: owner, role_id: 1)
    post user_session_path, params: { user: { email: owner.email, password: "a12345" } }

    # 개발용 이미지와 섞이지 않게 한다
    @root = BranchPictureUploader.root
    @upload_dir = Dir.mktmpdir
    BranchPictureUploader.root = @upload_dir
  end

  teardown do
    BranchPictureUploader.root = @root
    FileUtils.remove_entry(@upload_dir)
  end

  test "shows the saved settings" do
    get edit_admin_branch_path(@branch)
    assert_response :success
    assert_select "input[type=radio][checked]", 1
    assert_equal %w[1 3], css_select("input[name$='[payment_ids][]'][checked]").map { |input| input["value"] }
    assert_select "input[role=switch]", 3
  end

  test "updates settings in place" do
    setting_id = @branch.branch_setting.id
    other_company = Company.create!(title: "다른 회사")
    save_branch(title: "새 이름", company_id: other_company.id, setting: { use_group: "0", payment_ids: ["", "1", "2"] })
    assert_redirected_to admin_branch_path(@branch)

    @branch.reload
    assert_equal ["새 이름", "회사"], [@branch.title, @branch.company.title]
    assert_equal [setting_id, false, true, [1, 2]], [@branch.branch_setting.id, @branch.branch_setting.use_group, @branch.branch_setting.use_unique_number, @branch.branch_setting.payment_ids.sort]
    assert_equal [1, 1, 2], [BranchSetting.count, BranchSettingUserType.count, BranchSettingPayment.count]
  end

  test "every member type can be saved and drops point payment where unused" do
    { 3 => [1, 3], 2 => [1] }.each do |type, payments|
      save_branch(type: type, setting: { payment_ids: ["", "1", "3"] })
      assert_redirected_to admin_branch_path(@branch)
      setting = @branch.reload.branch_setting
      assert_equal [type, payments], [setting.user_type.id, setting.payment_ids.sort]
      get new_order_path
      assert_response :success
    end
  end

  test "keeps the settings when saving fails" do
    save_branch(setting: { payment_ids: [""] })
    assert_response :unprocessable_content
    assert_select ".alert-danger li", /결제방법/
    save_branch(title: "")
    assert_response :unprocessable_content
    assert_select ".edit-form__who strong", "본점"
    assert_equal [1, 3], @branch.reload.branch_setting.payment_ids.sort
  end

  test "adds, keeps and removes the picture" do
    upload = -> { fixture_file_upload(Rails.root.join("app/assets/images/btn_google.png"), "image/png") }
    2.times { save_branch(picture: { picture: upload.call }) }
    assert_equal 1, BranchPicture.count
    save_branch(picture: { picture: "", _destroy: "0" })
    assert_equal 1, BranchPicture.count
    get edit_admin_branch_path(@branch)
    assert_select ".picture-list img", 1
    save_branch(picture: { picture: "", _destroy: "1" })
    assert_equal 0, BranchPicture.count
  end

  test "creates a branch and keeps the input when it fails" do
    get new_admin_branch_path
    assert_response :success
    values = { title: "2호점", branch_setting_attributes: { use_group: "0", branch_setting_user_type_attributes: { user_type_id: 3 }, payment_ids: [""] }, branch_picture_attributes: { picture: "" } }
    post admin_branches_path, params: { branch: values }
    assert_response :unprocessable_content
    assert_select "input[name='branch[title]'][value='2호점']"
    assert_select "input[type=radio][checked][value='3']"

    values[:branch_setting_attributes][:payment_ids] = ["", "2"]
    post admin_branches_path, params: { branch: values }
    created = Branch.order(:id).last
    assert_redirected_to admin_branch_path(created)
    assert_equal [@branch.company_id, [2]], [created.company_id, created.branch_setting.payment_ids]
  end

  test "lists branches and switches between them" do
    second = Branch.create!(company: @branch.company, title: "2호점", branch_setting_attributes: {
      use_unique_number: false, branch_setting_user_type_attributes: { user_type_id: 2 }, branch_setting_payments_attributes: [{ payment_id: 2 }]
    })
    get admin_branches_path
    assert_select "tbody tr", 2
    assert_select "tbody .status-badge", 1
    assert_select "#branches a[data-turbo-method=delete]", 1
    assert_select "#branches a[data-turbo-method=delete][href='#{admin_branch_path(second)}']"
    assert_select ".tag", 3

    get admin_branch_path(@branch)
    assert_select ".detail-head .status-badge", "현재 사용 중"
    assert_select "#show-branch a[data-turbo-method=delete]", 0
    assert_select ".branch-switch", 0

    get admin_branch_path(second)
    assert_select ".detail-head .status-badge", 0
    assert_select ".setting-list .status-badge--off", 1
    get css_select(".branch-switch a").first["href"]
    follow_redirect!
    assert_select ".flash", /지점을 전환했습니다/
    get admin_branch_path(second)
    assert_select ".branch-switch", 0

    %w[en ja zh-CN].each do |locale|
      [admin_branches_path(locale: locale), admin_branch_path(@branch, locale: locale)].each do |path|
        get path
        assert_response :success
        assert_select ".translation_missing", 0
      end
    end
  end

  test "admin screens follow the switched branch" do
    @branch.branch_setting.update!(use_group: true, use_product_category: true)
    ProductCategory.create!(branch: @branch, title: "커피")
    second = Branch.create!(company: @branch.company, title: "2호점", branch_setting_attributes: {
      use_group: false, use_product_category: false, branch_setting_user_type_attributes: { user_type_id: 1 }, branch_setting_payments_attributes: [{ payment_id: 2 }]
    })
    get admin_users_path
    assert_select ".admin-sidebar__name", "본점"
    assert_select "a[href='#{admin_groups_path}']"
    assert_select "a[href='#{admin_points_path}']"

    get admin_branch_switch_path(second)
    get admin_users_path
    assert_select ".admin-sidebar__name", "2호점"
    assert_select "a[href='#{admin_groups_path}']", 0
    assert_select "a[href='#{admin_points_path}']", 0
    get new_admin_product_path
    assert_select "[name='product[product_category_id]']", 0

    # 회원형태에 따라 회원 메뉴가 없어진다
    second.branch_setting.branch_setting_user_type.update!(user_type_id: 2)
    get admin_orders_path
    assert_select ".admin-sidebar a[href='#{admin_users_path}']", 0

    # 주문하는 화면은 본인 지점 그대로
    get new_order_path
    assert_select ".site-header__title", "본점"

    # 다른 관리자가 지점을 지운 경우
    second.destroy!
    get admin_orders_path
    assert_response :success
    assert_select ".admin-sidebar__name", "본점"
    assert_equal @branch.id, session[:branch_id]
  end

  private

  def save_branch(title: "본점", type: 1, setting: {}, picture: { picture: "" }, **extra)
    patch admin_branch_path(@branch), params: { branch: { title: title, branch_picture_attributes: picture,
      branch_setting_attributes: { branch_setting_user_type_attributes: { user_type_id: type } }.merge(setting) }.merge(extra) }
  end
end
