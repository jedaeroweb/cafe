import { Controller } from "@hotwired/stimulus"

// 기간 라디오(오늘/1주/1개월/…/전체) 선택 시 시작일·종료일 채우기
export default class extends Controller {
  static targets = ["start", "end", "period"]

  select(event) {
    const value = event.target.value

    if (value === "all") {
      this.fill("", "")
      return
    }

    const days = parseInt(value, 10)
    if (Number.isNaN(days)) return

    const end = new Date()
    const start = new Date()
    start.setDate(end.getDate() - days)

    this.fill(this.format(start), this.format(end))
  }

  // 기간을 고르면 바로 검색한다 (이 동작을 연결한 화면만)
  submit() {
    this.element.requestSubmit()
  }

  // 날짜를 직접 바꾸면 고른 기간과 맞지 않으므로 선택을 푼다
  clearPeriod() {
    this.periodTargets.forEach((radio) => { radio.checked = false })
  }

  fill(start, end) {
    if (this.hasStartTarget) this.update(this.startTarget, start)
    if (this.hasEndTarget) this.update(this.endTarget, end)
  }

  update(input, value) {
    input.value = value
    input.classList.remove("highlight")
    void input.offsetWidth // restart animation
    input.classList.add("highlight")
  }

  format(date) {
    const pad = (n) => String(n).padStart(2, "0")
    return `${date.getFullYear()}-${pad(date.getMonth() + 1)}-${pad(date.getDate())}`
  }
}
