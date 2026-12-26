import { Controller } from "@hotwired/stimulus"

// 검색 창(<details>)을 열고 닫은 상태를 쿠키에 기억한다.
// 서버가 쿠키를 보고 처음부터 맞는 상태로 그리므로 화면이 깜빡이지 않는다
export default class extends Controller {
  static values = { cookie: String }

  // 뒤로 가기로 예전 화면이 나와도 마지막에 고른 상태로 맞춘다
  connect() {
    const saved = document.cookie.split("; ").find((item) => item.startsWith(`${this.cookieValue}=`))
    if (saved) this.element.open = !saved.endsWith("=closed")
  }

  // 누른 순간에는 아직 바뀌기 전이므로 반대 상태를 저장한다
  save() {
    const state = this.element.open ? "closed" : "open"
    document.cookie = `${this.cookieValue}=${state}; path=/; max-age=31536000; samesite=lax`
  }
}
