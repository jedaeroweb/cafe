import { Controller } from "@hotwired/stimulus"

// 상품 분류 탭: 클릭한 링크를 active 로 표시 (목록 갱신은 Turbo Frame 이 담당)
export default class extends Controller {
  static targets = ["link"]

  select(event) {
    this.linkTargets.forEach((link) => link.classList.toggle("active", link === event.currentTarget))
  }
}
