# 관리자 로그인. admins 테이블에는 비밀번호가 없으므로 관리자와 연결된 회원(User) 계정으로 인증한다
class Admins::SessionsController < ApplicationController
  rate_limit to: 10, within: 3.minutes, only: :create,
             with: -> { redirect_to new_admin_session_path, alert: t('auth.too_many_requests') }

  def new
  end

  def create
    email, password = params.fetch(:admin, {}).values_at(:email, :password).map(&:to_s)
    user = User.authenticate_by(email: email, password: password)

    unless user&.admin
      @email = email
      flash.now[:alert] = t('auth.invalid')
      return render :new, status: :unprocessable_content
    end

    start_new_session_for(user)
    start_admin_session_for(user)
    redirect_to admin_admin_root_path
  end
end
