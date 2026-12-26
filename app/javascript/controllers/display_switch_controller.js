import { Controller } from "@hotwired/stimulus"
import { patch, showSaveError } from "lib/patch"

// 목록의 표시 스위치: 누르면 바로 저장하고, 실패하면 되돌린다
export default class extends Controller {
  static targets = ["input", "label"]
  static values = { url: String, on: String, off: String }

  async save() {
    const enable = this.inputTarget.checked
    this.show(enable)
    this.inputTarget.disabled = true

    try {
      await patch(this.urlValue, { enable })
    } catch {
      this.inputTarget.checked = !enable
      this.show(!enable)
      showSaveError()
    } finally {
      this.inputTarget.disabled = false
    }
  }

  show(enable) {
    this.labelTarget.textContent = enable ? this.onValue : this.offValue
  }
}
