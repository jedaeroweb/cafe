# order_no 로 순서를 정하는 모델. 1, 2, 3… 순이며 화면에서는 ordered 스코프로 읽는다
module Sortable
  extend ActiveSupport::Concern

  class_methods do
    # ids 순서대로 자리를 바꾼다. records 의 나머지(목록의 다른 쪽에 있는 것)는 자리를 지킨다
    def sort_by_ids!(records, ids)
      transaction do
        current = records.ordered.pluck(:id, :order_no).to_h
        queue = ids.dup
        current.keys.map { |id| ids.include?(id) ? queue.shift : id }.each.with_index(1) do |id, order_no|
          where(id: id).update_all(order_no: order_no) unless current[id] == order_no
        end
      end
    end
  end
end
