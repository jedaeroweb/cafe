class BranchSetting < ApplicationRecord
  belongs_to :branch
  belongs_to :user, optional: true
  has_many :branch_setting_payments
  has_one :branch_setting_user_type
  has_many :payments, through: :branch_setting_payments
  has_one :user_type, through: :branch_setting_user_type
  validates :branch_setting_user_type, presence: true
  validates :branch_setting_payments, presence: true

  accepts_nested_attributes_for :branch_setting_user_type, allow_destroy: true, update_only: true
  accepts_nested_attributes_for :branch_setting_payments, allow_destroy: true

  # 결제방법만 바뀌면 이 설정은 '바뀐 것 없음'이 되어 지점을 저장할 때 검사를 건너뛴다.
  # 결제방법을 모두 뺀 채 저장되지 않도록 바뀐 것으로 표시한다
  def payment_ids=(ids)
    super
    enable_will_change!
  end
end
