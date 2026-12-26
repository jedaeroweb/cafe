import { Controller } from "@hotwired/stimulus"

// 메시지를 delay(ms) 뒤에 흐려지게 한 다음, 차지하던 자리를 위로 접어서 없앤다.
// 마우스를 올리거나 포커스가 있는 동안에는 사라지지 않는다.
export default class extends Controller {
  static values = { delay: { type: Number, default: 4000 } }

  connect() {
    this.resume()
  }

  disconnect() {
    this.pause()
  }

  pause() {
    clearTimeout(this.timer)
  }

  resume() {
    this.pause()
    this.timer = setTimeout(() => this.dismiss(), this.delayValue)
  }

  async dismiss() {
    if (this.dismissing) return
    this.dismissing = true
    this.pause()

    const element = this.element
    if (!window.matchMedia("(prefers-reduced-motion: reduce)").matches) {
      await this.play([{ opacity: 1 }, { opacity: 0 }], 400)

      const { height, marginBottom, paddingTop, paddingBottom } = getComputedStyle(element)
      element.style.overflow = "hidden"
      await this.play([
        { height, marginBottom, paddingTop, paddingBottom },
        { height: 0, marginBottom: 0, paddingTop: 0, paddingBottom: 0, borderTopWidth: 0, borderBottomWidth: 0 }
      ], 300)
    }
    element.remove()
  }

  // 화면을 떠나 애니메이션이 취소되어도 오류로 남지 않게 한다
  play(keyframes, duration) {
    return this.element.animate(keyframes, { duration, easing: "ease", fill: "forwards" }).finished.catch(() => {})
  }
}
