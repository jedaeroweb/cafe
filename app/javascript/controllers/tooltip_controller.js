import { Controller } from "@hotwired/stimulus"
import { Tooltip } from "bootstrap"

// data-controller="tooltip" 인 요소에 Bootstrap 툴팁을 붙인다. 내용은 title 속성.
export default class extends Controller {
  connect() {
    this.tooltip = Tooltip.getOrCreateInstance(this.element)
  }

  disconnect() {
    this.tooltip?.dispose()
    this.tooltip = null
  }
}
