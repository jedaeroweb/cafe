# 관리자 로그인. admins 테이블에는 비밀번호가 없으므로 관리자와 연결된 회원(User) 계정으로 인증한다
class Admins::SessionsController < ApplicationController
  def new
  end

  def create
    email, password = params.fetch(:admin, {}).values_at(:email, :password).map(&:to_s)
    user = User.find_for_database_authentication(email: email)

    unless user&.valid_password?(password) && user.admin
      @email = email
      flash.now[:alert] = t('devise.failure.invalid', authentication_keys: t(:email))
      return render :new, status: :unprocessable_entity
    end

    # 이전 로그인의 정보가 남지 않도록 비운다
    locale = session[:locale]
    reset_session
    session[:locale] = locale

    sign_in(:user, user)
    session[:branch_id] = user.branch_id
    session[:admin_id] = user.admin.id
    redirect_to admin_admin_root_path
  end
end
