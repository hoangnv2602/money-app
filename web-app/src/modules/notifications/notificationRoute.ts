/** Trang mở ra khi bấm một thông báo. Cùng luật với `routeOf` ở `public/push-sw.js`, file đó không import được gì. */
export function notificationRoute({ type, relatedId }: { type: string; relatedId?: string | null }): string | undefined {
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
      return `/transactions?walletId=${encodeURIComponent(relatedId ?? "")}`
  }
}
