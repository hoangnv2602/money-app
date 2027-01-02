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
        <span aria-hidden className="absolute -end-1 -top-1 flex h-5 min-w-5 items-center justify-center rounded-full bg-expense px-1 text-[11px] leading-none font-bold text-white ring-2 ring-card">
          {unread > 9 ? "9+" : unread}
        </span>
      )}
    </Link>
  )
}
