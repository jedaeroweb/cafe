import { Controller } from "@hotwired/stimulus"

// 라이트/다크/자동 테마 선택
// <div data-controller="theme">
//   <span data-theme-target="icon"></span>
//   <button data-theme-target="option" data-action="theme#select" data-theme-value-param="dark">
export default class extends Controller {
  static targets = ["icon", "option"]

  connect() {
    this.mediaQuery = window.matchMedia("(prefers-color-scheme: dark)")
    this.onSystemChange = () => {
      if (this.storedTheme === "auto") this.apply("auto")
    }
    this.mediaQuery.addEventListener("change", this.onSystemChange)
    this.apply(this.preferredTheme)
  }

  disconnect() {
    this.mediaQuery.removeEventListener("change", this.onSystemChange)
  }

  select({ params: { value } }) {
    localStorage.setItem("theme", value)
    this.apply(value)
  }

  apply(theme) {
    const resolved = theme === "auto" ? (this.mediaQuery.matches ? "dark" : "light") : theme
    document.documentElement.setAttribute("data-bs-theme", resolved)

    this.optionTargets.forEach((option) => {
      option.classList.toggle("active", option.dataset.themeValueParam === theme)
    })

    if (this.hasIconTarget) {
      const option = this.optionTargets.find((o) => o.dataset.themeValueParam === theme)
      this.iconTarget.textContent = option?.querySelector(".icon")?.textContent.trim() ?? ""
    }
  }

  get storedTheme() {
    return localStorage.getItem("theme")
  }

  get preferredTheme() {
    return this.storedTheme || (this.mediaQuery.matches ? "dark" : "light")
  }
}
