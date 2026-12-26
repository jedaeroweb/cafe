class Product < ApplicationRecord
  include Sortable

  translates :title

  has_rich_text :content

  # 관리자가 정한 순서(1, 2, 3…). 새 상품은 0 이라 맨 앞에 온다
  scope :ordered, -> { order(order_no: :asc, id: :desc) }

  validates_presence_of :title, :price
  belongs_to :branch, counter_cache: true
  belongs_to :product_category, counter_cache: true, optional: true
  has_many :order_products
  has_many :orders, through: :order_products
  has_many :product_pictures, dependent: :destroy

  validate do
    if product_category && will_save_change_to_product_category_id? && product_category.branch_id != branch_id
      errors.add(:product_category_id, :invalid)
    end
  end

  # 지난 주문에 상품명이 남아 있어야 하므로 주문된 상품은 지우지 않는다 (대신 숨긴다)
  before_destroy prepend: true do
    if order_products.exists?
      errors.add(:base, I18n.t(:product_has_orders))
      throw :abort
    end
  end

  accepts_nested_attributes_for :product_pictures, allow_destroy: true,
                                reject_if: ->(attributes) { attributes['id'].blank? && attributes['picture'].blank? }
end
