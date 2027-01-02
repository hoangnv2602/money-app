"use client"

import { ChevronRight } from "lucide-react"
import Link from "next/link"
import { AppIcon } from "@/modules/categories"
import { en, plural, t } from "@/shared/lib/i18n"
import { formatMoney } from "@/shared/utils/money"
import { dueWhen, useBills } from "./recurring.api"

const DAYS_AHEAD = 3

/** Nhắc hoá đơn quá hạn hoặc sắp tới hạn, gộp một thẻ như trang chủ của app. Tải hỏng thì ẩn, trang Hoá đơn sẽ báo lỗi. */
export function BillsDue() {
  const { data } = useBills()
  const due = (data ?? []).flatMap((group) => group.bills).filter((bill) => bill.isActive && bill.daysUntilNextRun <= DAYS_AHEAD)
  if (due.length === 0) return null

  const [first] = due
  const days = first.daysUntilNextRun
  const when =
    days < 0
      ? dueWhen(days)
      : days === 0
        ? t("hạn trả hôm nay", "due today")
        : days === 1
          ? t("hạn trả ngày mai", "due tomorrow")
          : t(`hạn trả sau ${days} ngày`, en`due in ${plural(days, "day")}`)
  const headline = `${first.description}: ${when}`

  return (
    <Link href="/bills" className="flex items-center gap-3 rounded-2xl bg-expense/10 p-4 hover:bg-expense/15">
      <AppIcon name="bill" className="size-9" />
      <span className="min-w-0 flex-1">
        <span className="block text-sm font-bold">{due.length === 1 ? headline : t(`${due.length} hoá đơn cần trả`, en`${plural(due.length, "bill")} to pay`)}</span>
        <span className="block text-xs text-muted">{due.length === 1 ? formatMoney(first.amount, first.walletCurrency ?? "") : headline}</span>
      </span>
      <ChevronRight aria-hidden className="size-4 text-muted" />
    </Link>
  )
}
