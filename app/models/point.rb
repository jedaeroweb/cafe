class Point < ApplicationRecord
  belongs_to :user_point, counter_cache: true
  has_many :users, through: :user_point

  validates :point, numericality: { only_integer: true, other_than: 0 }

  # 회원의 잔액(user_points.point)을 포인트 내역과 맞춘다
  after_create { change_balance(point) }
  after_update { change_balance(point - point_before_last_save) }
  after_destroy { change_balance(-point) unless destroyed_by_association }

  private

  def change_balance(amount)
    UserPoint.update_counters(user_point_id, point: amount)
  end
end
