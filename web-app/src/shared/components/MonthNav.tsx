"use client"

import { ChevronLeft, ChevronRight } from "lucide-react"
import { usePathname, useRouter, useSearchParams } from "next/navigation"
import { monthKey, parseMonth, shiftMonth, type Month } from "@/shared/utils/month"

/** Bộ lọc nằm trên địa chỉ trang, để tải lại hay bấm Back vẫn ra đúng thứ đang xem. */
export function useUrlFilters() {
  const router = useRouter()
  const pathname = usePathname()
  const params = useSearchParams()

  const set = (changes: Record<string, string | null>) => {
    const next = new URLSearchParams(params)
    for (const [key, value] of Object.entries(changes)) {
      if (value) next.set(key, value)
      else next.delete(key)
    }
    const query = next.toString()
    router.push(query ? `${pathname}?${query}` : pathname, { scroll: false })
  }

  return { params, month: parseMonth(params.get("month")), set }
}

export function MonthNav({ month, onChange }: { month: Month; onChange: (key: string) => void }) {
  const button = "rounded-lg p-2 hover:bg-subtle"
  return (
    <div className="flex h-11 items-center rounded-xl bg-card px-1 shadow-card">
      <button type="button" aria-label="Tháng trước" className={button} onClick={() => onChange(monthKey(shiftMonth(month, -1)))}>
        <ChevronLeft className="size-4" />
      </button>
      <span aria-live="polite" className="min-w-32 text-center text-sm font-bold">
        Tháng {month.month}/{month.year}
      </span>
      <button type="button" aria-label="Tháng sau" className={button} onClick={() => onChange(monthKey(shiftMonth(month, 1)))}>
        <ChevronRight className="size-4" />
      </button>
    </div>
  )
}
