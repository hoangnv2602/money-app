/**
 * Nhận thông báo đẩy khi trang đã đóng. Đọc thẳng nội dung Firebase gửi tới, nên không phải tải thư viện Firebase từ ngoài
 * vào và không cần cấu hình ở đây.
 */
const routeOf = ({ type, relatedId } = {}) => {
  switch (type) {
    case "reminder":
      return "/reminders"
    case "recurring_rule":
      return "/recurring"
    case "bill":
      return "/bills"
    case "budget":
      return "/budgets"
    case "credit_due":
    case "wallet_invitation":
      return "/wallets"
    case "own_activity":
      return "/transactions"
    case "shared_wallet":
      return `/transactions?walletId=${encodeURIComponent(relatedId)}`
    default:
      return "/overview"
  }
}

const openPages = () => self.clients.matchAll({ type: "window", includeUncontrolled: true })

self.addEventListener("push", (event) => {
  const { notification, data } = event.data?.json() ?? {}
  if (!notification) return

  event.waitUntil(
    (async () => {
      // Luôn hiện, kể cả khi trang đang mở: Safari thu hồi quyền của trang nhận mà không hiện gì.
      await self.registration.showNotification(notification.title, {
        body: notification.body,
        icon: "/icon.png",
        data: { url: routeOf(data) },
      })
      for (const page of await openPages()) page.postMessage({ type: "push" })
    })(),
  )
})

self.addEventListener("notificationclick", (event) => {
  event.notification.close()
  const { url } = event.notification.data

  event.waitUntil(
    (async () => {
      const [page] = await openPages()
      if (!page) return self.clients.openWindow(url)
      // Trang tự chuyển màn, không tải lại, nên không mất thứ đang xem dở ở phần còn lại.
      page.postMessage({ type: "open", url })
      return page.focus()
    })(),
  )
})
