"use client"

import { keepPreviousData, useQuery } from "@tanstack/react-query"
import { http } from "@/shared/lib/http"
import { withQuery } from "@/shared/lib/query"

export interface ReportCategory {
  /** Null là những khoản không gắn danh mục. */
  categoryId: string | null
  name: string
  icon?: string | null
  color?: string | null
  amount: number
  percent: number
  children: ReportCategory[]
}

export interface Report {
  currency: string
  hasOtherCurrency: boolean
  openingBalance?: number | null
  closingBalance?: number | null
  otherChange?: number | null
  totalIncome: number
  totalExpense: number
  netAmount: number
  averageDailyIncome: number
  averageDailyExpense: number
  income: ReportCategory[]
  expense: ReportCategory[]
  /** `name` null là chính mình. Rỗng khi chỉ có một người ghi. */
  members: { name: string | null; income: number; expense: number }[]
}

export interface CashFlow {
  currency: string
  periods: { from: string; to: string; income: number; expense: number }[]
  averageIncome: number
  averageExpense: number
}

export interface ReportScope {
  walletId: string | null
  categoryId: string | null
}

export const useReport = (from: string, to: string, scope: ReportScope) =>
  useQuery({
    queryKey: ["report", from, to, scope],
    queryFn: () => http.get<Report>(withQuery("/transactions/report", { from, to, ...scope })),
    placeholderData: keepPreviousData,
  })

export const useCashFlow = (dates: string[], scope: ReportScope) =>
  useQuery({
    queryKey: ["cash-flow", dates, scope],
    queryFn: () => {
      const path = withQuery("/transactions/cash-flow", scope)
      return http.get<CashFlow>(`${path}${path.includes("?") ? "&" : "?"}${dates.map((date) => `dates=${date}`).join("&")}`)
    },
    enabled: dates.length > 1,
  })
