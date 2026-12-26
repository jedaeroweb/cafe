class Admin::AdminController < ApplicationController
  load_and_authorize_resource
  before_action :set_branch_setting

  def current_ability
    @current_ability ||= AdminAbility.new(current_admin)
  end

  rescue_from CanCan::AccessDenied do |_exception|
    if current_admin
      render file: "#{Rails.root}/public/403.html", status: 403, layout: false
    else
      redirect_to new_user_session_path
    end
  end

  def layout
    if params[:no_layout]
      false
    else
      if params[:popup]
        'admin/popup'
      else
        'admin/application'
      end
    end
  end

  protected

  # 관리자를 고치거나 지울 수 있는지. 자기보다 권한이 높은 관리자는 건드리지 못한다
  def can_manage_admin?(user)
    return false unless can?(:edit, user.user_admin)

    user == current_admin || user.role.nil? || current_admin.role.rank <= user.role.rank
  end

  # 관리자 화면은 전환한 지점의 이름과 설정을 따른다
  def find_current_branch
    branch = switchable_branches.find_by(id: session[:branch_id])
    return branch if branch

    # 전환한 지점이 그사이 없어졌으면 본인 지점으로 돌아간다
    session[:branch_id] = current_user.branch_id
    super
  end

  # 같은 회사에서 쓰고 있는 지점. 설정이 없으면 관리자 화면을 그릴 수 없으므로 뺀다
  def switchable_branches
    Branch.where(company_id: current_admin.branch.company_id, enable: true)
          .where(id: BranchSetting.where(enable: true).joins(:branch_setting_user_type).select(:branch_id))
  end
end
