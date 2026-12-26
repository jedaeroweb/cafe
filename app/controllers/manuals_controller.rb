# 사용 설명서 (DEMO=true). 내용은 config/locales/support.*.yml 의 manual 에 있다
class ManualsController < ApplicationController
  # 단계와 아이콘. 이 순서대로 나온다
  STEPS = { signup: 'person_add', branch: 'storefront', products: 'local_cafe', order: 'touch_app', manage: 'point_of_sale',
            members: 'group', staff: 'admin_panel_settings', install: 'dns' }.freeze

  def show
  end
end
