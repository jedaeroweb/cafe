import { Controller } from "@hotwired/stimulus"

// 주문 화면의 회원 검색/선택
export default class extends Controller {
  static targets = [
    "search", "label", "word", "list", "body", "pagination", "prev", "next", "rowTemplate", "emptyTemplate",
    "info", "userId", "name", "phone"
  ]

  static values = { url: { type: String, default: "/admin/users.json" }, perPage: { type: Number, default: 10 } }

  connect() {
    this.page = 1
  }

  // 검색 기준(이름/전화번호/고유번호) 변경
  changeField(event) {
    const label = event.target.closest(".form-check")?.querySelector("label")
    if (this.hasLabelTarget && label) this.labelTarget.textContent = label.textContent.trim()
    if (this.hasWordTarget) {
      this.wordTarget.value = ""
      this.wordTarget.focus()
    }
  }

  submit(event) {
    event.preventDefault()
    this.page = 1
    this.load()
  }

  prevPage(event) {
    event.preventDefault()
    if (this.page <= 1) return
    this.page -= 1
    this.load()
  }

  nextPage(event) {
    event.preventDefault()
    this.page += 1
    this.load()
  }

  // 목록에서 회원 선택 (행 클릭 또는 라디오)
  pick(event) {
    const row = event.currentTarget.closest("tr")
    const radio = row.querySelector('input[type="radio"]')
    if (radio) radio.checked = true
    this.select({ id: row.dataset.userId, name: row.dataset.userName, phone: row.dataset.userPhone })
  }

  // 선택 취소
  cancel(event) {
    event.preventDefault()
    if (this.hasInfoTarget) this.infoTarget.style.display = "none"
    if (this.hasSearchTarget) this.searchTarget.style.display = ""
    if (this.hasUserIdTarget) this.userIdTarget.value = ""
  }

  // --- private ---

  async load() {
    const form = this.searchTarget.querySelector("form")
    const formData = new FormData(form)
    const url = new URL(this.urlValue, window.location.origin)
    url.searchParams.set("search_field", formData.get("search_field") || "")
    url.searchParams.set("search_word", (formData.get("search_word") || "").trim())
    url.searchParams.set("per_page", this.perPageValue)
    url.searchParams.set("page", this.page)

    const response = await fetch(url, { headers: { Accept: "application/json" } })
    if (!response.ok) return
    const users = await response.json()

    if (this.page === 1 && users.length === 1) {
      this.listTarget.style.display = "none"
      this.updatePagination(users)
      this.select(users[0])
      return
    }

    this.render(users)
  }

  render(users) {
    this.listTarget.style.display = ""
    this.bodyTarget.replaceChildren()

    if (users.length === 0) {
      this.bodyTarget.appendChild(this.emptyTemplateTarget.content.firstElementChild.cloneNode(true))
    } else {
      users.forEach((user) => {
        const row = this.rowTemplateTarget.content.firstElementChild.cloneNode(true)
        row.dataset.userId = user.id
        row.dataset.userName = user.name ?? ""
        row.dataset.userPhone = this.formatPhone(user.phone)
        row.querySelector('input[type="radio"]').value = user.id
        row.querySelector(".name").textContent = user.name ?? ""
        row.querySelector(".phone").textContent = this.formatPhone(user.phone)
        this.bodyTarget.appendChild(row)
      })
    }

    this.updatePagination(users)
  }

  updatePagination(users) {
    if (!this.hasPaginationTarget) return
    const hasPrev = this.page > 1
    const hasNext = users.length >= this.perPageValue
    this.paginationTarget.hidden = !hasPrev && !hasNext
    if (this.hasPrevTarget) this.prevTarget.disabled = !hasPrev
    if (this.hasNextTarget) this.nextTarget.disabled = !hasNext
  }

  select(user) {
    if (this.hasUserIdTarget) this.userIdTarget.value = user.id
    if (this.hasNameTarget) this.nameTarget.textContent = user.name ?? ""
    if (this.hasPhoneTarget) this.phoneTarget.textContent = this.formatPhone(user.phone) || "-"
    if (this.hasInfoTarget) this.infoTarget.style.display = ""
    if (this.hasSearchTarget) this.searchTarget.style.display = "none"
  }

  formatPhone(value) {
    if (!value) return ""
    return String(value).replace(/[^0-9]/g, "").replace(/^(0(?:2|[0-9]{2}))([0-9]+)([0-9]{4})$/, "$1-$2-$3")
  }
}
