"use client"

import { useQuery } from "@tanstack/react-query"
import { http } from "@/shared/lib/http"
import { withQuery } from "@/shared/lib/query"
import { currentMonth, monthKey, type Month } from "@/shared/utils/month"

export interface Budget {
  id: string
  walletName?: string | null
  name: string
  currency: string
  amount: number
  spentAmount: number
  remainingAmount: number
  usagePercent: number
  periodType: number
  periodTypeName: string
  startDate: string
  endDate: string
  isRecurring: boolean
  categoryId?: string | null
  categoryName?: string | null
}

/**
 * Ngân sách đang chạy trong tháng. Tháng này thì lấy theo hôm nay để ngân sách tuần ra đúng
 * tuần đang sống; tháng khác thì lấy giữa tháng, giống app.
 *
 * Ngày ghép bằng Date.UTC: API cắt về ngày theo UTC, gửi 0 giờ Việt Nam là lùi mất một ngày.
 */
export function useBudgets(month: Month) {
  const now = new Date()
  const day = monthKey(month) === monthKey(currentMonth(now)) ? now.getDate() : 15
  const date = new Date(Date.UTC(month.year, month.month - 1, day)).toISOString()
  return useQuery({
    queryKey: ["budgets", date],
    queryFn: () => http.get<Budget[]>(withQuery("/budgets", { date })),
  })
}
