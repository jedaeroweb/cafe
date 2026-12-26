require "test_helper"

class Admin::OrdersChannelTest < ActionCable::Channel::TestCase
  setup do
    Payment.create!(id: 1, title: "현금결제")
    UserType.create!(id: 1, title: "익명사용자만 사용")
    @mine, @other = %w[a b].map { |title| create_branch(Company.create!(title: title)) }
    @user = User.create!(email: "a@example.com", branch: @mine, name: "회원", password: "a12345")
  end

  test "admins receive orders of their own company only" do
    Role.create!(id: 1, title: "전체관리자", role: "super_administrator")
    UserAdmin.create!(user: @user, role_id: 1)
    stub_connection current_user: @user.reload

    subscribe branch_id: @mine.id
    assert subscription.confirmed?
    assert_has_stream "admin_orders:#{@mine.id}"

    subscribe branch_id: @other.id
    assert subscription.rejected?
  end

  test "members are rejected" do
    stub_connection current_user: @user
    subscribe branch_id: @mine.id
    assert subscription.rejected?
  end

  private

  def create_branch(company)
    Branch.create!(company: company, title: "지점", branch_setting_attributes: {
      use_unique_number: true, use_product_category: true,
      branch_setting_user_type_attributes: { user_type_id: 1 },
      branch_setting_payments_attributes: [{ payment_id: 1 }]
    })
  end
end
