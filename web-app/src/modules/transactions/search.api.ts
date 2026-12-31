"use client"

import { keepPreviousData, useQuery } from "@tanstack/react-query"
import type { CurrencyTotal } from "@/shared/components/CurrencyTotals"
import { http } from "@/shared/lib/http"
import { withQuery } from "@/shared/lib/query"
import type { Month } from "@/shared/utils/month"
import { PAGE_SIZE, type Transaction } from "./transactions.api"

/** Trường trống là không lọc theo nó. Khớp `SearchTransactionsRequest` bên API. */
export interface SearchFilter {
  keyword?: string | null
  walletId?: string | null
  categoryId?: string | null
  eventId?: string | null
  type?: string | null
  minAmount?: string | null
  maxAmount?: string | null
  startDate?: string
  endDate?: string
}

export const useSearch = (filter: SearchFilter, page = 1) => {
  const key = JSON.stringify(filter)
  return useQuery({
    queryKey: ["transactions", "search", key, page],
    queryFn: () => http.getPaged<Transaction>(withQuery("/transactions/search", { ...filter, page, pageSize: PAGE_SIZE })),
    // Chỉ giữ trang cũ khi lật trang; đổi điều kiện mà còn hiện kết quả trước là sai.
    placeholderData: (previous, query) => (query?.queryKey[2] === key ? keepPreviousData(previous) : undefined),
  })
}

export const useSearchTotals = (filter: SearchFilter) =>
  useQuery({
    queryKey: ["transactions", "search-totals", JSON.stringify(filter)],
    queryFn: () =>
      http.get<{ transactionCount: number; totals: CurrencyTotal[]; hasUncounted: boolean }>(
        withQuery("/transactions/search/totals", filter),
      ),
  })

export interface CalendarDay {
  date: string
  transactionCount: number
  /** Trống khi ngày này chỉ có khoản bằng loại tiền khác. */
  net?: number | null
  /** Trống với ngày chưa tới. */
  endBalance?: number | null
}

export const useCalendar = ({ year, month }: Month, walletId: string | null) =>
  useQuery({
    queryKey: ["transactions", "calendar", year, month, walletId],
    queryFn: () =>
      http.get<{ currency: string; days: CalendarDay[]; hasOtherCurrency: boolean }>(
        withQuery("/transactions/calendar", { year, month, walletId }),
      ),
  })
