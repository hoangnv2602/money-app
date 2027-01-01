"use client"

import { useQuery } from "@tanstack/react-query"
import type { Transaction } from "@/modules/transactions"
import { http } from "@/shared/lib/http"
import { en, plural, t } from "@/shared/lib/i18n"
import { withQuery } from "@/shared/lib/query"
import { useWrite } from "@/shared/lib/useWrite"
import { formatDay } from "@/shared/utils/month"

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

/** "Lan" và "lan " là một người, giống `DebtBalance.KeyOf` bên API. */
export const keyOf = (name: string) => name.trim().toLowerCase().replace(/\s+/g, " ")

/** Trùng tên người khác là gộp hai người. */
export const useRenamePerson = () => useWrite((input: { name: string; newName: string }) => http.put<number>("/transactions/debts/person", input))

/** Hạn đã qua, hôm nay, hoặc còn xa thì ghi ngày. */
export function dueLabel({ dueDate, daysUntilDue: days }: Debt): string | null {
  if (!dueDate || days == null) return null
  if (days < 0) return t(`Quá hạn ${-days} ngày`, en`${plural(-days, "day")} overdue`)
  return days === 0 ? t("Hạn trả hôm nay", "Due today") : t(`Hạn trả ${formatDay(dueDate.slice(0, 10))}`, en`Due ${formatDay(dueDate.slice(0, 10))}`)
}
