"use client"

import { Bell } from "lucide-react"
import Link from "next/link"
import { en, t } from "@/shared/lib/i18n"
import { useNotifications } from "./notifications.api"

export function NotificationBell() {
  const unread = useNotifications().data?.filter(({ isRead }) => !isRead).length ?? 0
  const label = unread > 0 ? t(`Thông báo, ${unread} chưa đọc`, en`Notifications, ${unread} unread`) : t("Thông báo", "Notifications")

  return (
    <Link href="/notifications" aria-label={label} className="relative inline-flex h-10 items-center rounded-xl bg-track px-3 transition hover:brightness-95">
      <Bell className="size-4" />
      {unread > 0 && (
        <span aria-hidden className="absolute -end-1 -top-1 min-w-4 rounded-full bg-expense px-1 text-center text-[10px] leading-4 font-bold text-white">
          {unread > 99 ? "99+" : unread}
        </span>
      )}
    </Link>
  )
}
