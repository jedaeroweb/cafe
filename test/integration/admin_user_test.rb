require "test_helper"

class AdminUserTest < ActionDispatch::IntegrationTest
  setup do
    Payment.create!(id: 1, title: "현금결제")
    UserType.create!(id: 1, title: "익명사용자만 사용")
    Role.create!(id: 1, title: "전체관리자", role: "super_administrator")
    @branch = create_branch("지점")
    @owner = User.create!(email: "owner@example.com", branch: @branch, name: "점주", password: "a12345")
    UserAdmin.create!(user: @owner, role_id: 1)
    @member = User.create!(email: "member@example.com", branch: @branch, name: "회원", phone: "010-1111-2222", password: "a12345")
    @group = Group.create!(branch: @branch, title: "VIP")
    post user_session_path, params: { user: { email: @owner.email, password: "a12345" } }
  end

  test "puts a member in a group and takes them out" do
    other = Group.create!(branch: create_branch("다른 지점"), title: "남의 그룹")
    get edit_admin_user_path(@member)
    assert_select "input[name='user[email]'][value='member@example.com']"
    assert_select "select[name='user[user_group_attributes][group_id]'] option", { text: "VIP", count: 1 }
    assert_select "option", { text: "남의 그룹", count: 0 }

    save({ group_id: @group.id })
    assert_redirected_to admin_user_path(@member)
    follow_redirect!
    assert_select "a[href=?]", admin_group_path(@group), "VIP"

    save({ group_id: other.id })
    assert_response :unprocessable_content
    assert_equal @group, @member.reload.group

    # 사용을 끈 그룹이라도 지금 그룹은 선택된 채로 남는다
    @group.update!(enable: false)
    get edit_admin_user_path(@member)
    assert_select "option[selected]", "VIP"

    save({ group_id: "" })
    assert_nil @member.reload.group
    assert_equal 0, UserGroup.count
  end

  test "ignores groups when the branch does not use them" do
    @branch.branch_setting.update!(use_group: false)
    get edit_admin_user_path(@member)
    assert_select "[name*=user_group]", 0
    save({ group_id: @group.id })
    assert_nil @member.reload.group
    get admin_user_path(@member)
    assert_response :success
  end

  test "creates a member with a group" do
    get new_admin_user_path
    assert_select "input[name='user[password]'][required]"
    %w[a b].each do |name|
      assert_difference "User.count" do
        post admin_users_path, params: { user: { name: name, email: "#{name}@example.com", password: "a12345", phone: "", user_group_attributes: { group_id: @group.id } } }
      end
    end
    assert_equal [@group, @branch], [User.last.group, User.last.branch]
    post admin_users_path, params: { user: { name: "", email: "" } }
    assert_response :unprocessable_content
  end

  test "changes the password only when given" do
    save({}, password: "")
    assert @member.reload.authenticate("a12345")
    save({}, password: "b12345", email: "new@example.com")
    assert @member.reload.authenticate("b12345")
    assert_equal "new@example.com", @member.email
  end

  test "operators cannot change the login of an admin" do
    boss = User.create!(email: "boss@example.com", branch: @branch, name: "사장", password: "a12345")
    UserAdmin.create!(user: boss, role_id: 1)
    Role.create!(id: 4, title: "운영자", role: "operator")
    @owner.user_admin.update!(role_id: 4)

    get edit_admin_user_path(boss)
    assert_select "input[name='user[email]'], input[name='user[password]']", 0
    patch admin_user_path(boss), params: { user: { name: "사장", email: "x@example.com", password: "hacked1" } }
    assert_equal "boss@example.com", boss.reload.email
    assert boss.authenticate("a12345")
  end

  private

  def save(group, **user)
    user[:user_group_attributes] = group if group.present?
    patch admin_user_path(@member), params: { user: { name: "회원", **user } }
  end

  def create_branch(title)
    Branch.create!(company: Company.create!(title: "회사"), title: title, branch_setting_attributes: {
      use_unique_number: true, use_group: true,
      branch_setting_user_type_attributes: { user_type_id: 1 },
      branch_setting_payments_attributes: [{ payment_id: 1 }]
    })
  end
end
