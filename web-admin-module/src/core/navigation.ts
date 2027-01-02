import { NAV_ITEMS, type NavItem } from "@/configs/constants"
import type { User } from "@/modules/auth/types/auth.types"
import { hasPermission } from "@/modules/auth/utils"

/** Các mục menu mà vai trò của người này vào được. */
export function navItemsFor(user: User | null): NavItem[] {
  return NAV_ITEMS.flatMap((item) => {
    if (!item.children) return hasPermission(user, item.permission!) ? [item] : []
    const children = item.children.filter((child) => hasPermission(user, child.permission))
    return children.length > 0 ? [{ ...item, children }] : []
  })
}

/** Trang mở ra sau khi đăng nhập: vai trò hạn chế có thể không xem được Tổng quan. */
export function homeOf(user: User | null): string {
  const first = navItemsFor(user)[0]
  return first?.href ?? first?.children?.[0].href ?? "/profile"
}
