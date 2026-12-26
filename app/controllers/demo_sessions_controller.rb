# 가입 없이 주문 화면을 체험하는 로그인 (DEMO_USER_EMAIL 이 설정된 경우에만 동작)
class DemoSessionsController < ApplicationController
  def create
    user = User.demo
    return redirect_to(new_user_session_path, alert: t('demo.unavailable')) unless user

    start_new_session_for(user)
    redirect_to order_screen_path
  end
end
