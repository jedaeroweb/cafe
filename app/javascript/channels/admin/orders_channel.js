import consumer from "channels/consumer"

// 열려 있는 주문 목록의 지점 주문만 받는다 (controllers/order_feed_controller.js)
export function subscribeToOrders(branchId, tbody) {
    return consumer.subscriptions.create(
        { channel: "Admin::OrdersChannel", branch_id: branchId },
        {
            received(data) {
                if (data.event === "order_created") prependOrderRow(tbody, data)
            }
        }
    )
}

// 회원 이름은 회원이 직접 정하는 값이므로 HTML 로 해석되지 않게 한다
function escapeHtml(value) {
    const element = document.createElement("div")
    element.textContent = value ?? ""
    return element.innerHTML
}

function prependOrderRow(container, order) {
    const tEdit   = container.dataset.i18nEdit
    const tDelete = container.dataset.i18nDelete
    const tConfirmDelete = container.dataset.i18nConfirmDelete

    const row = document.createElement("tr")

    row.innerHTML = `
    <td>${order.order_id}</td>
    <td>${escapeHtml(order.user_name)}</td>
    <td>${escapeHtml(order.payments.join(" "))}</td>
    <td>${escapeHtml(order.products.join(" "))}</td>
    <td class="text-right">${order.payment}</td>
    <td class="text-right d-none d-sm-table-cell">${order.created_at}</td>
    <td class="text-center">
        <a class="btn btn-secondary" href="/admin/orders/${order.order_id}/edit">${tEdit}</a>
        <a data-turbo-confirm="${tConfirmDelete}" data-turbo-method="delete" class="btn btn-danger" rel="nofollow" href="/admin/orders/${order.order_id}">${tDelete}</a>
    </td>
  `

    container.prepend(row)

// 1️⃣ 먼저 highlight만
    row.classList.add("fade-highlight")

// 2️⃣ 브라우저가 한 프레임 그린 뒤 fade-out
    setTimeout(() => {
        row.classList.add("fade-out")
    }, 50)
}
