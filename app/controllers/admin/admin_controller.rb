class Admin::AdminController < ApplicationController
  load_and_authorize_resource
  before_action :set_branch_setting
  helper_method :current_admin, :admin_signed_in?

  # 회원 로그인이 끝났으면 세션에 남은 admin_id 는 쓰지 않는다
  def current_admin
    return unless current_user && session[:admin_id]

    @current_admin ||= Admin.find_by(id: session[:admin_id])
  end

  def admin_signed_in?
    current_admin.present?
  end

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
end
