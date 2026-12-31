"use client"

import { useQuery } from "@tanstack/react-query"
import { http } from "@/shared/lib/http"
import { useWrite } from "@/shared/lib/useWrite"

export interface Bill {
  id: string
  walletId: string
  walletName?: string | null
  walletCurrency?: string | null
  categoryId: string
  categoryName?: string | null
  description: string
  amount: number
  frequency: number
  dayOfMonth?: number | null
  nextRunDate: string
  /** Âm là đã quá hạn. */
  daysUntilNextRun: number
  lastRunDate?: string | null
  isActive: boolean
}

export interface BillGroup {
  key: "overdue" | "soon" | "later" | "finished"
  totals: { currency: string; amount: number }[]
  bills: Bill[]
}

/** Trùng số với `RecurrenceFrequency` bên api/. */
export const FREQUENCIES = [
  { value: 1, label: "Hàng ngày" },
  { value: 2, label: "Hàng tuần" },
  { value: 3, label: "Hai tuần một lần" },
  { value: 4, label: "Hàng tháng" },
  { value: 5, label: "Hàng quý" },
  { value: 6, label: "Hàng năm" },
]
export const isMonthBased = (frequency: number) => frequency >= 4

export const frequencyLabel = (frequency: number) => FREQUENCIES.find((item) => item.value === frequency)?.label

export const dueWhen = (days: number) =>
  days < 0 ? `quá hạn ${-days} ngày` : days === 0 ? "hôm nay" : days === 1 ? "ngày mai" : `sau ${days} ngày`

export const useBills = () => useQuery({ queryKey: ["bills"], queryFn: () => http.get<BillGroup[]>("/recurring-transactions/bills") })

export interface CreateBillInput {
  id: string
  description: string
  amount: number
  categoryId: string
  walletId: string
  frequency: number
  startDate: string
  endDate?: string
}

export const useCreateBill = () =>
  useWrite((input: CreateBillInput) => http.post<Bill>("/recurring-transactions", { ...input, transactionType: 2, isBill: true }))

export interface UpdateBillInput {
  description?: string
  amount?: number
  frequency?: number
  dayOfMonth?: number
  isActive?: boolean
  /** Hạn của kỳ muốn bỏ qua. */
  skipDueDate?: string
}

export const useUpdateBill = () =>
  useWrite(({ id, input }: { id: string; input: UpdateBillInput }) => http.put<Bill>(`/recurring-transactions/${id}`, input))
export const useDeleteBill = () => useWrite((id: string) => http.delete(`/recurring-transactions/${id}`))
