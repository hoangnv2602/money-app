"use client"

import { ChevronLeft, ChevronRight } from "lucide-react"
import { usePathname, useRouter, useSearchParams } from "next/navigation"
import { t } from "@/shared/lib/i18n"
import { useMonthStart } from "@/shared/lib/monthStart"
import { type Month, monthKey, monthLabel, monthSpan, parseMonth, shiftMonth } from "@/shared/utils/month"

/** Bộ lọc nằm trên địa chỉ trang, để tải lại hay bấm Back vẫn ra đúng thứ đang xem. */
export function useUrlFilters() {
  const router = useRouter()
  const pathname = usePathname()
  const params = useSearchParams()
  const startDay = useMonthStart()

  const set = (changes: Record<string, string | null>) => {
    const next = new URLSearchParams(params)
    for (const [key, value] of Object.entries(changes)) {
      if (value) next.set(key, value)
      else next.delete(key)
    }
    const query = next.toString()
    router.push(query ? `${pathname}?${query}` : pathname, { scroll: false })
  }

  return { params, month: parseMonth(params.get("month"), startDay), set }
}

export function MonthNav({ month, onChange }: { month: Month; onChange: (key: string) => void }) {
  const button = "rounded-lg p-2 hover:bg-subtle"
  return (
    <div className="flex h-11 items-center rounded-xl bg-card px-1 shadow-card">
      <button type="button" aria-label={t("Tháng trước", "Last month")} className={button} onClick={() => onChange(monthKey(shiftMonth(month, -1)))}>
        <ChevronLeft className="size-4" />
      </button>
      <span aria-live="polite" className="min-w-32 text-center text-sm font-bold">
        {monthLabel(month)}
        {monthSpan(month) && <span className="block text-[11px] leading-3 font-normal text-muted">{monthSpan(month)}</span>}
      </span>
      <button type="button" aria-label={t("Tháng sau", "Next month")} className={button} onClick={() => onChange(monthKey(shiftMonth(month, 1)))}>
        <ChevronRight className="size-4" />
      </button>
    </div>
  )
}
