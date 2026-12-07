import { Controller } from "@hotwired/stimulus"
import { Modal } from "bootstrap"

// 주문 화면: 상품 카드 ↔ 주문 목록(장바구니) 동기화, 합계, 단계 전환
//
// 상품 카드:  <article data-order-target="product" data-product-id data-product-price data-product-title>
//               ... <input type="number" data-order-target="quantity" data-action="change->order#changeQuantity">
// 주문 목록:  <tbody data-order-target="cart"> <tr data-order-target="emptyRow"> ...
//             <template data-order-target="rowTemplate"> (data-field="title|price|quantity|productIdInput|quantityInput")
export default class extends Controller {
  static targets = [
    "product", "quantity", "cart", "row", "rowTemplate", "emptyRow", "total", "count",
    "completeButton", "orderLayer", "paymentLayer"
  ]

  static values = {
    selectFirstMessage: String,
    locale: { type: String, default: "ko-KR" },
    currency: { type: String, default: "KRW" }
  }

  connect() {
    this.refresh()
  }

  // Turbo Frame 으로 상품 목록이 바뀌면 장바구니 수량을 카드에 반영
  productTargetConnected(product) {
    const row = this.findRow(product.dataset.productId)
    const input = this.quantityInput(product)
    if (input) input.value = row ? row.dataset.quantity : 0
    product.classList.toggle("is-selected", !!row)
  }

  // 상품 카드 클릭 → 1개 추가
  increment(event) {
    const product = event.currentTarget.closest("[data-product-id]")
    const row = this.findRow(product.dataset.productId)
    this.setQuantity(product, (row ? Number(row.dataset.quantity) : 0) + 1)
  }

  // 상품 카드 − 버튼 → 1개 빼기
  decrement(event) {
    const product = event.currentTarget.closest("[data-product-id]")
    const row = this.findRow(product.dataset.productId)
    if (row) this.setQuantity(product, Number(row.dataset.quantity) - 1)
  }

  // 상품 카드 수량 직접 입력
  changeQuantity(event) {
    const product = event.currentTarget.closest("[data-product-id]")
    this.setQuantity(product, parseInt(event.currentTarget.value, 10) || 0)
  }

  // 주문 목록 + / - / 취소
  plus(event) {
    const row = event.currentTarget.closest("tr")
    this.setQuantity(row, Number(row.dataset.quantity) + 1)
  }

  minus(event) {
    const row = event.currentTarget.closest("tr")
    this.setQuantity(row, Number(row.dataset.quantity) - 1)
  }

  remove(event) {
    this.setQuantity(event.currentTarget.closest("tr"), 0)
  }

  clear() {
    this.rowTargets.forEach((row) => row.remove())
    this.quantityTargets.forEach((input) => (input.value = 0))
    this.productTargets.forEach((product) => product.classList.remove("is-selected"))
    this.refresh()
  }

  // 상품 선택 완료 → 결제 단계
  complete(event) {
    event.preventDefault()
    if (this.rowTargets.length === 0) {
      if (this.selectFirstMessageValue) alert(this.selectFirstMessageValue)
      return
    }
    this.toggleLayers(false)
    window.scrollTo({ top: 0, behavior: "smooth" })
  }

  // 다시 선택
  selectAgain(event) {
    event.preventDefault()
    this.toggleLayers(true)
  }

  // 상품 상세 정보 모달
  async showInfo(event) {
    event.preventDefault()
    event.stopPropagation()

    const modalElement = document.getElementById("myModal")
    if (!modalElement) return

    const url = new URL(event.params.url, window.location.origin)
    url.searchParams.set("popup", "true")

    const response = await fetch(url, { headers: { Accept: "text/html" } })
    if (!response.ok) return

    modalElement.innerHTML = await response.text()
    Modal.getOrCreateInstance(modalElement).show()
  }

  // --- private ---

  // source: 상품 카드(article) 또는 주문 행(tr), 둘 다 data-product-* 를 가짐
  setQuantity(source, quantity) {
    const { productId, productPrice, productTitle } = source.dataset
    quantity = Math.max(0, quantity)

    let row = this.findRow(productId)

    if (quantity === 0) {
      row?.remove()
    } else {
      if (!row) {
        row = this.buildRow(productId, productTitle, productPrice)
        this.cartTarget.appendChild(row)
        this.highlight(row)
      }
      this.updateRow(row, quantity)
    }

    const product = this.productTargets.find((p) => p.dataset.productId === productId)
    if (product) {
      const input = this.quantityInput(product)
      if (input) input.value = quantity
      product.classList.toggle("is-selected", quantity > 0)
    }

    this.refresh()
  }

  buildRow(productId, title, price) {
    const row = this.rowTemplateTarget.content.firstElementChild.cloneNode(true)
    row.dataset.productId = productId
    row.dataset.productTitle = title
    row.dataset.productPrice = price

    const productIdInput = this.field(row, "productIdInput")
    productIdInput.name = productIdInput.name.replace("__ID__", productId)
    productIdInput.value = productId

    const quantityInput = this.field(row, "quantityInput")
    quantityInput.name = quantityInput.name.replace("__ID__", productId)

    this.field(row, "title").textContent = title
    return row
  }

  updateRow(row, quantity) {
    const amount = quantity * Number(row.dataset.productPrice)
    row.dataset.quantity = quantity
    row.dataset.amount = amount
    this.field(row, "quantityInput").value = quantity
    this.field(row, "quantity").textContent = quantity
    this.field(row, "price").textContent = this.currency(amount)
  }

  refresh() {
    const hasRows = this.rowTargets.length > 0

    const total = this.rowTargets.reduce((sum, row) => sum + Number(row.dataset.amount || 0), 0)
    const count = this.rowTargets.reduce((sum, row) => sum + Number(row.dataset.quantity || 0), 0)

    this.emptyRowTargets.forEach((el) => (el.hidden = hasRows))
    this.completeButtonTargets.forEach((el) => el.classList.toggle("disabled", !hasRows))
    this.totalTargets.forEach((el) => (el.textContent = this.currency(total)))
    this.countTargets.forEach((el) => (el.textContent = count))
  }

  toggleLayers(orderStep) {
    this.orderLayerTargets.forEach((el) => el.classList.toggle("layer-hidden", !orderStep))
    this.paymentLayerTargets.forEach((el) => el.classList.toggle("layer-hidden", orderStep))
  }

  findRow(productId) {
    return this.rowTargets.find((row) => row.dataset.productId === String(productId))
  }

  quantityInput(product) {
    return this.quantityTargets.find((input) => product.contains(input))
  }

  field(row, name) {
    return row.querySelector(`[data-field="${name}"]`)
  }

  highlight(row) {
    row.classList.add("fade-highlight")
    requestAnimationFrame(() => setTimeout(() => row.classList.add("fade-out"), 50))
  }

  currency(amount) {
    return Number(amount).toLocaleString(this.localeValue, { style: "currency", currency: this.currencyValue })
  }
}
