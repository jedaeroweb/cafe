import { Controller } from "@hotwired/stimulus"
import { Turbo } from "@hotwired/turbo-rails"

// N초 카운트다운 후 url 로 이동
export default class extends Controller {
  static values = { url: String, seconds: { type: Number, default: 10 } }

  connect() {
    this.left = this.secondsValue
    this.interval = setInterval(() => this.tick(), 1000)
  }

  disconnect() {
    clearInterval(this.interval)
  }

  tick() {
    this.left -= 1
    const counter = this.element.querySelector("#timer_span")
    if (counter) counter.textContent = this.left

    if (this.left <= 0) {
      clearInterval(this.interval)
      Turbo.visit(this.urlValue)
    }
  }
}
