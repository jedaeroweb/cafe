import { Controller } from "@hotwired/stimulus"

// 언어 선택 드롭다운: 선택한 locale 을 현재 페이지 URL 에 붙여 다시 연다
// (POST 실패 후 렌더된 /users 같은 주소는 GET 으로 열 수 없으므로 가입 화면으로 보낸다)
export default class extends Controller {
  static targets = ["option"]

  connect() {
    this.markActive(document.documentElement.getAttribute("lang") || "ko")
  }

  select(event) {
    event.preventDefault()
    const locale = event.params.locale
    if (!locale) return

    this.markActive(locale)

    const url = new URL(window.location.href)
    if (url.pathname === "/users") url.pathname = "/users/new"
    url.searchParams.set("locale", locale)
    window.location.href = url.toString()
  }

  markActive(locale) {
    this.optionTargets.forEach((option) => {
      const active = option.dataset.languageLocaleParam === locale
      option.classList.toggle("active", active)
      if (active) {
        option.setAttribute("aria-current", "true")
      } else {
        option.removeAttribute("aria-current")
      }
    })
  }
}
