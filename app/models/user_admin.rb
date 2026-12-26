# 이것이 있는 회원이 관리자다. 무엇을 할 수 있는지는 role 이 정한다 (AdminAbility)
class UserAdmin < ApplicationRecord
  belongs_to :user, counter_cache: true
  belongs_to :role
end
