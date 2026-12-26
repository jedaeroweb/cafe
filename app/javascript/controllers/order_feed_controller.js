import { Controller } from "@hotwired/stimulus"
import { subscribeToOrders } from "channels/admin/orders_channel"

// 관리자 주문 목록: 새 주문을 실시간으로 맨 위에 넣는다
export default class extends Controller {
  static values = { branch: Number }

  connect() {
    this.subscription = subscribeToOrders(this.branchValue, this.element)
  }

  disconnect() {
    this.subscription.unsubscribe()
  }
}
