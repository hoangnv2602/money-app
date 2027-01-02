"use client"

import Link from "next/link"
import { useEffect, useRef, useState } from "react"
import { AppIcon, type AppIconName } from "@/modules/categories"
import { PageHeader } from "@/shared/components/PageHeader"
import { Card, Empty, QueryView } from "@/shared/components/states"
import { LOCALE, t } from "@/shared/lib/i18n"
import { cn } from "@/shared/utils/cn"
import { notificationRoute } from "./notificationRoute"
import { useMarkNotificationsRead, useNotifications, type AppNotification } from "./notifications.api"

const timeFormat = new Intl.DateTimeFormat(LOCALE, { dateStyle: "short", timeStyle: "short" })

const ICONS: Record<string, AppIconName> = {
  recurring_rule: "recurring",
  bill: "bill",
  budget: "budget",
  credit_due: "creditCard",
  wallet_invitation: "invite",
  shared_wallet: "people",
  own_activity: "phone",
}

function Row({ item, isNew }: { item: AppNotification; isNew: boolean }) {
  const route = notificationRoute(item)
  const content = (
    <>
      <AppIcon name={ICONS[item.type] ?? "bell"} className="size-10 shrink-0" />
      <span className="min-w-0 flex-1">
        <span className={cn("block text-sm wrap-anywhere", isNew ? "font-bold" : "font-medium")}>{item.title}</span>
        {item.body && <span className="block text-sm wrap-anywhere">{item.body}</span>}
        <span className="block text-xs text-muted">{timeFormat.format(new Date(item.createdAt))}</span>
      </span>
      {isNew && <span role="img" aria-label={t("Chưa đọc", "Unread")} className="mt-1.5 size-2 shrink-0 rounded-full bg-primary" />}
    </>
  )
  const className = "flex items-start gap-3 rounded-xl px-3 py-2.5"
  return (
    <li>
      {route ? (
        <Link href={route} className={cn(className, "hover:bg-subtle")}>
          {content}
        </Link>
      ) : (
        <div className={className}>{content}</div>
      )}
    </li>
  )
}

export function NotificationsPage() {
  const query = useNotifications()
  const { mutate: markRead } = useMarkNotificationsRead()
  const items = query.data
  const sentUpTo = useRef("")

  // Mở trang là coi như đã đọc hết, nhưng vẫn phải chỉ ra cái nào mới.
  const [fresh, setFresh] = useState<ReadonlySet<string>>(new Set())
  const unread = items?.filter(({ id, isRead }) => !isRead && !fresh.has(id)) ?? []
  if (unread.length > 0) setFresh(new Set([...fresh, ...unread.map(({ id }) => id)]))

  useEffect(() => {
    const newest = items?.find(({ isRead }) => !isRead)?.createdAt
    // Gửi hỏng thì thôi, không gửi lại mãi: lần mở trang sau sẽ gửi.
    if (!newest || newest === sentUpTo.current) return
    sentUpTo.current = newest
    markRead(newest)
  }, [items, markRead])

  return (
    <>
      <PageHeader title={t("Thông báo", "Notifications")} />
      <QueryView query={query}>
        {(notifications) => (
          <Card className={notifications.length > 0 ? "p-2" : undefined}>
            {notifications.length === 0 ? (
              <Empty>
                {t("Nhắc nhở, hoá đơn, ngân sách và thay đổi ở ví dùng chung sẽ hiện ở đây.", "Reminders, bills, budgets and changes in shared wallets will show up here.")}
              </Empty>
            ) : (
              <ul>
                {notifications.map((item) => (
                  <Row key={item.id} item={item} isNew={fresh.has(item.id)} />
                ))}
              </ul>
            )}
          </Card>
        )}
      </QueryView>
    </>
  )
}
