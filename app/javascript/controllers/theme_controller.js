import { Controller } from "@hotwired/stimulus"

// 라이트/다크 테마 전환. 저장값이 없거나 'auto' 이면 시스템 설정을 따른다.
// <button data-controller="theme" data-action="theme#toggle">
export default class extends Controller {
  connect() {
    this.mediaQuery = window.matchMedia("(prefers-color-scheme: dark)")
    this.apply = this.apply.bind(this)
    this.mediaQuery.addEventListener("change", this.apply)
    this.apply()
  }

  disconnect() {
    this.mediaQuery.removeEventListener("change", this.apply)
  }

  toggle() {
    localStorage.setItem("theme", this.currentTheme === "dark" ? "light" : "dark")
    this.apply()
  }

  apply() {
    document.documentElement.setAttribute("data-bs-theme", this.currentTheme)
  }

  get currentTheme() {
    const stored = localStorage.getItem("theme")
    if (stored === "light" || stored === "dark") return stored
    return this.mediaQuery.matches ? "dark" : "light"
  }
}
