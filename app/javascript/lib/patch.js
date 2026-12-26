// 목록에서 바로 저장하는 컨트롤러(sortable, display-switch)가 함께 쓴다

export async function patch(url, body) {
  const response = await fetch(url, {
    method: "PATCH",
    headers: {
      "Content-Type": "application/json",
      Accept: "application/json",
      "X-CSRF-Token": document.querySelector("meta[name=csrf-token]")?.content ?? ""
    },
    body: JSON.stringify(body)
  })
  // 로그인이 끊기면 로그인 화면으로 넘어가므로 이것도 실패로 본다
  if (!response.ok || response.redirected) throw new Error(`HTTP ${response.status}`)
}

// admin/shared/_save_failed 의 메시지를 화면 위쪽에 보여준다
export function showSaveError() {
  const template = document.getElementById("save-failed")
  if (!template) return

  document.getElementById("messages")?.replaceChildren(template.content.cloneNode(true))
  window.scrollTo({ top: 0 })
}
