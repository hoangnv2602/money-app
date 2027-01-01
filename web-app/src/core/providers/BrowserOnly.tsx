"use client"

import { useSyncExternalStore, type ReactNode } from "react"

const noSubscription = () => () => {}

/** Server không biết chữ trên trang phải là tiếng gì (xem `i18n.ts`), nên chờ trình duyệt rồi mới vẽ nội dung. */
export function BrowserOnly({ children }: { children: ReactNode }) {
  const isBrowser = useSyncExternalStore(
    noSubscription,
    () => true,
    () => false,
  )
  return isBrowser && children
}
