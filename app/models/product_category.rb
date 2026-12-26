class ProductCategory < ApplicationRecord
  include Sortable

  # 관리자가 정한 순서. 새 분류는 맨 뒤에 온다
  scope :ordered, -> { order(:order_no, :id) }
  before_create { self.order_no = self.class.where(branch_id: branch_id).maximum(:order_no).to_i + 1 }

  translates :title
  validates_presence_of :branch_id, :title
  belongs_to :branch, counter_cache: true
  has_many :products, dependent: :destroy

  # 주문된 상품은 지울 수 없으므로 그런 상품이 든 분류도 지우지 않는다
  before_destroy prepend: true do
    if OrderProduct.exists?(product_id: products.select(:id))
      errors.add(:base, I18n.t(:product_category_has_orders))
      throw :abort
    end
  end
end
