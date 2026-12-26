# 관리자는 UserAdmin 이 있는 회원이다. 회원 화면을 그대로 쓰고 권한만 더 고른다
class Admin::AdminsController < Admin::UsersController
  # 대상은 User 지만 권한은 UserAdmin 으로 확인한다
  skip_load_and_authorize_resource
  prepend_before_action :authorize_admins
  before_action :require_manageable, only: [:edit, :update, :destroy, :toggle_enable]

  def index
    params[:per_page] = 10 unless params[:per_page].present?

    admins = listed_model.where(branch_id: session[:branch_id])
    @admin_count = admins.count
    @admins = admins.includes(:user_picture, user_admin: { role: :translations }).page(params[:page]).per(params[:per_page]).order(id: :desc)
  end

  def new
    @user = User.new
    @user.build_user_admin
  end

  # 회원 계정은 남기고 관리자 권한만 해제한다
  def destroy
    return redirect_to(admin_admins_url, alert: t(:cannot_delete_self), status: :see_other) if @user == current_admin

    @user.user_admin.destroy!
    redirect_to admin_admins_url, notice: t(:admin_revoked), status: :see_other
  end

  private

  def authorize_admins
    action = { 'index' => :read, 'show' => :read, 'new' => :create, 'create' => :create, 'destroy' => :delete }.fetch(action_name, :update)
    authorize! action, UserAdmin
  end

  def require_manageable
    raise CanCan::AccessDenied unless can_manage_admin?(@user || set_user)
  end

  def listed_model
    User.where(id: UserAdmin.select(:user_id))
  end

  # 다른 지점으로 전환한 상태에서도 본인 정보는 열 수 있다
  def set_user
    @user = listed_model.where(branch_id: session[:branch_id]).or(listed_model.where(id: current_admin.id)).find(params[:id])
  end

  # 관리자는 권한이 꼭 있어야 한다. 비우면 저장하지 않고 안내한다 (권한 해제는 삭제로 한다)
  def role_attributes(user)
    attributes = super
    return attributes if attributes&.key?(:role_id)

    { role_id: nil } if attributes || user.nil?
  end

  def admin_screen? = true
  def member_path(user) = admin_admin_path(user)
  def members_path = admin_admins_path
  def edit_member_path(user) = edit_admin_admin_path(user)
end
