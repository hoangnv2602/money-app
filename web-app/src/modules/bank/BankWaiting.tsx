"use client"

import { ChevronRight } from "lucide-react"
import Link from "next/link"
import { AppIcon } from "@/modules/categories"
import { en, plural, t } from "@/shared/lib/i18n"
import { useBankTransactions } from "./bank.api"

/** Chưa xác nhận thì số dư chưa đổi, nên nhắc ngay ở Tổng quan. */
export function BankWaiting() {
  const count = useBankTransactions().data?.length ?? 0
  if (count === 0) return null
  return (
    <Link href="/bank" className="flex items-center gap-3 rounded-2xl bg-primary/10 p-4 hover:bg-primary/15">
      <AppIcon name="bank" className="size-9" />
      <span className="min-w-0 flex-1 text-sm font-bold">{t(`${count} khoản ngân hàng báo chưa ghi vào sổ`, en`${plural(count, "bank transaction")} not recorded yet`)}</span>
      <ChevronRight aria-hidden className="size-4 text-muted" />
    </Link>
  )
}
