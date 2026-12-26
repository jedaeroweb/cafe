import { Controller } from "@hotwired/stimulus"
import { patch, showSaveError } from "lib/patch"

// 손잡이를 끌어 행 순서를 바꾸고 저장한다 (마우스·터치 공용, 키보드는 위/아래 화살표).
// 끄는 행은 그대로 두고 이웃 행을 옮긴다. 끄는 행을 옮기면 터치가 끊길 수 있다.
export default class extends Controller {
  static targets = ["row"]
  static values = { url: String }

  connect() {
    this.saved = this.ids
    this.queue = Promise.resolve()
    this.move = this.move.bind(this)
    this.end = this.end.bind(this)
  }

  disconnect() {
    this.stopListening()
  }

  start(event) {
    if (event.button !== 0 || this.dragged) return
    event.preventDefault()
    event.currentTarget.focus()

    this.dragged = this.rowOf(event)
    this.pointerId = event.pointerId
    this.dragged.classList.add("is-dragging")
    document.addEventListener("pointermove", this.move)
    document.addEventListener("pointerup", this.end)
    document.addEventListener("pointercancel", this.end)
  }

  move(event) {
    if (event.pointerId !== this.pointerId) return

    const y = event.clientY
    const middle = (row) => {
      const { top, height } = row.getBoundingClientRect()
      return top + height / 2
    }
    let previous, next
    while ((previous = this.dragged.previousElementSibling) && y < middle(previous)) this.dragged.after(previous)
    while ((next = this.dragged.nextElementSibling) && y > middle(next)) this.dragged.before(next)

    // 화면 끝에 닿으면 조금씩 스크롤한다
    if (y < 80) window.scrollBy({ top: -12, behavior: "instant" })
    else if (y > window.innerHeight - 40) window.scrollBy({ top: 12, behavior: "instant" })
  }

  end(event) {
    if (event.pointerId !== this.pointerId) return

    const row = this.dragged
    this.stopListening()
    this.save(row)
  }

  // 키보드로 한 칸씩 옮기기
  step(event) {
    const row = this.rowOf(event)
    const sibling = event.key === "ArrowUp" ? row.previousElementSibling : row.nextElementSibling
    event.preventDefault()
    if (!sibling) return

    event.key === "ArrowUp" ? row.after(sibling) : row.before(sibling)
    this.save(row)
  }

  // 연달아 옮겨도 요청이 뒤바뀌지 않게 차례로 보낸다
  save(row) {
    const ids = this.ids
    this.queue = this.queue.then(async () => {
      if (ids.join() === this.saved.join()) return

      try {
        await patch(this.urlValue, { ids })

        this.saved = ids
        row.classList.add("is-saved")
        setTimeout(() => row.classList.remove("is-saved"), 900)
      } catch {
        this.restore()
      }
    })
  }

  // 저장하지 못하면 마지막으로 저장된 순서로 되돌리고 알린다
  restore() {
    const rows = new Map(this.rowTargets.map((row) => [row.dataset.id, row]))
    const parent = this.rowTargets[0]?.parentElement
    this.saved.forEach((id) => parent?.append(rows.get(id)))
    showSaveError()
  }

  stopListening() {
    this.dragged?.classList.remove("is-dragging")
    this.dragged = null
    this.pointerId = null
    document.removeEventListener("pointermove", this.move)
    document.removeEventListener("pointerup", this.end)
    document.removeEventListener("pointercancel", this.end)
  }

  rowOf(event) {
    return event.currentTarget.closest("[data-sortable-target~=row]")
  }

  get ids() {
    return this.rowTargets.map((row) => row.dataset.id)
  }
}
