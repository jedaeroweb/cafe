class UserType < ApplicationRecord
  # 관리자에 회원 메뉴가 없고 포인트를 쓰지 않는 형태
  WITHOUT_POINTS = 2

  translates :title
  has_one :branch_setting_user_type
end
