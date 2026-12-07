import { Controller } from "@hotwired/stimulus"

// 주문 시작 화면: 언어 라디오 선택 시 제목·버튼 문구를 해당 언어로 미리 보여줌
export default class extends Controller {
  static targets = ["title", "submit"]

  change({ params: { title, submit } }) {
    if (this.hasTitleTarget && title) this.titleTarget.textContent = title
    if (this.hasSubmitTarget && submit) this.submitTarget.value = submit
  }
}
