# DEMO=true 일 때의 첫 화면. 내용은 config/locales/support.*.yml 의 intro 에 있다
class HomeController < ApplicationController
  # 기능과 아이콘. 이 순서대로 나온다
  FEATURES = { order: 'touch_app', live: 'notifications_active', products: 'local_cafe', members: 'group',
               branches: 'storefront', languages: 'language' }.freeze

  # 안내 화면은 로그인 전에만 보여준다. 로그인하면 주문 화면이 첫 화면이다
  def index
    return unless user_signed_in?

    flash.keep
    redirect_to order_screen_path
  end
end
