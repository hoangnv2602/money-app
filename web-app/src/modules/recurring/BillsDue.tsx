"use client"

import { ChevronRight, ReceiptText } from "lucide-react"
import Link from "next/link"
import { plural, t } from "@/shared/lib/i18n"
import { formatMoney } from "@/shared/utils/money"
import { dueWhen, useBills } from "./recurring.api"

const DAYS_AHEAD = 3

/** Nhắc hoá đơn quá hạn hoặc sắp tới hạn, gộp một thẻ như trang chủ của app. Tải hỏng thì ẩn, trang Hoá đơn sẽ báo lỗi. */
export function BillsDue() {
  const { data } = useBills()
  const due = (data ?? []).flatMap((group) => group.bills).filter((bill) => bill.isActive && bill.daysUntilNextRun <= DAYS_AHEAD)
  if (due.length === 0) return null

  const [first] = due
  const when = dueWhen(first.daysUntilNextRun)
  const headline = `${first.description}: ${first.daysUntilNextRun < 0 ? when : t(`hạn trả ${when}`, `due ${when}`)}`

  return (
    <Link href="/bills" className="flex items-center gap-3 rounded-2xl bg-expense/10 p-4 hover:bg-expense/15">
      <ReceiptText aria-hidden className="size-5 shrink-0 text-expense" />
      <span className="min-w-0 flex-1">
        <span className="block text-sm font-bold">{due.length === 1 ? headline : t(`${due.length} hoá đơn cần trả`, `${plural(due.length, "bill")} to pay`)}</span>
        <span className="block text-xs text-muted">{due.length === 1 ? formatMoney(first.amount, first.walletCurrency ?? "") : headline}</span>
      </span>
      <ChevronRight aria-hidden className="size-4 text-muted" />
    </Link>
  )
}
