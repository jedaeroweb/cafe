# 가입 없이 주문 화면을 체험하는 로그인 (DEMO_USER_EMAIL 이 설정된 경우에만 동작)
class DemoSessionsController < ApplicationController
  def create
    user = User.demo
    return redirect_to(new_user_session_path, alert: t('demo.unavailable')) unless user

    # 이전 로그인의 admin_id 등이 체험 세션에 남지 않도록 비운다
    locale = session[:locale]
    reset_session
    session[:locale] = locale

    sign_in(:user, user)
    redirect_to root_path
  end
end
