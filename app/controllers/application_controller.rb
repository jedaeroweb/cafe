class ApplicationController < ActionController::Base
  include Authentication

  layout :layout
  helper_method :order_screen_path

  before_action :set_locale
  before_action :set_title
  before_action :set_branch_setting

  def set_title
    if user_signed_in?
        @branch=Branch.find(current_user.branch_id)
        @title=@branch.title
    else
      @title=t(:title)
    end
  end

  def current_ability
    @current_ability ||= UserAbility.new(current_user)
  end

  rescue_from CanCan::AccessDenied do |exception|
    session[:return_to_after_authenticating] = request.fullpath
    redirect_to new_user_session_path, :notice => t(:login_first)
  end

  def set_locale
    I18n.locale = params[:locale] || session[:locale] || I18n.default_locale
    session[:locale] = I18n.locale
  end

  def layout
    if(params[:no_layout])
      return nil
    else
      return 'application'
    end
  end


  protected

  # 주문 화면 주소. DEMO=true 이면 첫 화면이 안내 화면이라 따로 연다
  def order_screen_path(options = {})
    DemoHelper.demo? ? new_order_path(options) : root_path(options)
  end

  def set_branch_setting
    unless current_user
      return false
    end

    @current_branch = find_current_branch
    @current_branch_setting = BranchSetting.where(branch_id: @current_branch, enable: true).first

    @use_point = false

    unless @current_branch_setting.user_type.id == 2
      @current_branch_setting.payments.each do |payment|
        if payment.id == 3
          @use_point = true
        end
      end
    end
  end

  def find_current_branch
    Branch.where(id: current_user.branch_id, enable: true).first
  end
end
