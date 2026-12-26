class Branch < ApplicationRecord
  include SinglePicture

  translates :title
  validates_presence_of :title
  belongs_to :company, counter_cache: true
  has_one :branch_picture, dependent: :destroy
  has_one :branch_setting, dependent: :destroy
  has_many :users, dependent: :destroy
  has_many :admins, -> { where(id: UserAdmin.select(:user_id)) }, class_name: 'User'
  has_many :product_categories, dependent: :destroy
  has_many :products, dependent: :destroy
  has_many :orders, dependent: :destroy

  # 매출 기록이 함께 사라지지 않게, 주문이 있는 지점은 지우지 않는다
  before_destroy prepend: true do
    if orders.exists?
      errors.add(:base, I18n.t(:branch_has_orders))
      throw :abort
    end
  end

  accepts_picture :branch_picture
  # update_only: 저장할 때 설정을 새로 만들지 않고 있는 것을 고친다
  accepts_nested_attributes_for :branch_setting, allow_destroy: true, update_only: true
end
