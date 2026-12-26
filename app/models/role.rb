class Role < ApplicationRecord
  # 권한이 높은 순서
  RANKS = %w[super_administrator administrator sub_administrator operator sub_operator reader].freeze

  translates :title
  validates_presence_of :title
  has_many :user_admins, dependent: :restrict_with_error

  # 작을수록 높다
  def rank
    RANKS.index(role) || RANKS.size
  end
end
