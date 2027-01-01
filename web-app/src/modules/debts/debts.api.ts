"use client"

import { useQuery } from "@tanstack/react-query"
import type { Transaction } from "@/modules/transactions"
import { http } from "@/shared/lib/http"
import { withQuery } from "@/shared/lib/query"

export interface Debt {
  name: string
  currency: string
  /** Dương = họ nợ mình, âm = mình nợ họ, 0 = đã xong. */
  net: number
  dueDate?: string | null
  daysUntilDue?: number | null
  walletId: string
}

export interface DebtBook {
  totals: { currency: string; owedToMe: number; iOwe: number }[]
  debts: Debt[]
  unnamedCount: number
}

export const useDebtBook = () =>
  useQuery({ queryKey: ["debts"], queryFn: () => http.get<DebtBook>("/transactions/debts") })

export const useDebtTransactions = (name: string, currency: string) =>
  useQuery({
    queryKey: ["debts", name, currency],
    queryFn: () => http.get<Transaction[]>(withQuery("/transactions/debts/items", { name, currency })),
  })

/** Hạn đã qua, hôm nay, hoặc còn xa thì ghi ngày. */
export function dueLabel({ dueDate, daysUntilDue: days }: Debt): string | null {
  if (!dueDate || days == null) return null
  if (days < 0) return `Quá hạn ${-days} ngày`
  return days === 0 ? "Hạn trả hôm nay" : `Hạn trả ${dueDate.slice(0, 10).split("-").reverse().join("/")}`
}
