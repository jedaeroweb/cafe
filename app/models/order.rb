class Order < ApplicationRecord
  after_initialize :default_values

  validates_presence_of :transaction_date, :price, :discount, :payment
  validates :payment, numericality: { only_integer: true, in: 0..2_147_483_647 }, allow_nil: true
  # 회원을 지우면 주문은 회원 없이 남는다. 남은 주문도 수정할 수 있어야 하므로 등록할 때만 확인한다
  validates_presence_of :user_id, on: :create
  belongs_to :branch, counter_cache: true
  belongs_to :user, counter_cache: true, optional: true
  has_many :order_payments
  has_many :payments, through: :order_payments
  has_many :order_products, dependent: :destroy
  has_many :products, through: :order_products
  validates :order_products, presence: true
  accepts_nested_attributes_for :order_products, allow_destroy: true

  # 다른 매장의 회원이나 상품을 붙여 이름을 알아내지 못하게 한다
  validate :same_branch_records

  private

  def same_branch_records
    errors.add(:user_id, :invalid) if user && will_save_change_to_user_id? && user.branch_id != branch_id

    changed = order_products.select { |op| op.product && op.will_save_change_to_product_id? }
    errors.add(:order_products, :invalid) if changed.any? { |op| op.product.branch_id != branch_id }
  end

  def default_values
    self.transaction_date ||= Date.today
  end
end
