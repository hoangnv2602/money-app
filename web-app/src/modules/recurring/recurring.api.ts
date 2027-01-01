"use client"

import { useQuery } from "@tanstack/react-query"
import { http } from "@/shared/lib/http"
import { en, plural, t } from "@/shared/lib/i18n"
import { useWrite } from "@/shared/lib/useWrite"

/** Quy tắc lặp lại. Hoá đơn chỉ nhắc, còn giao dịch định kỳ thì server tự ghi khi tới hạn. */
export interface RecurringRule {
  id: string
  walletId: string
  walletName?: string | null
  walletCurrency?: string | null
  categoryId: string
  categoryName?: string | null
  description: string
  amount: number
  transactionType: number
  frequency: number
  dayOfMonth?: number | null
  nextRunDate: string
  /** Âm là đã quá hạn. */
  daysUntilNextRun: number
  lastRunDate?: string | null
  isBill: boolean
  isActive: boolean
}

export interface BillGroup {
  key: "overdue" | "soon" | "later" | "finished"
  totals: { currency: string; amount: number }[]
  bills: RecurringRule[]
}

/** Trùng số với `RecurrenceFrequency` bên api/. */
export const FREQUENCIES = [
  { value: 1, label: t("Hàng ngày", "Daily") },
  { value: 2, label: t("Hàng tuần", "Weekly") },
  { value: 3, label: t("Hai tuần một lần", "Every two weeks") },
  { value: 4, label: t("Hàng tháng", "Monthly") },
  { value: 5, label: t("Hàng quý", "Quarterly") },
  { value: 6, label: t("Hàng năm", "Yearly") },
]
export const isMonthBased = (frequency: number) => frequency >= 4

export const frequencyLabel = (frequency: number) => FREQUENCIES.find((item) => item.value === frequency)?.label

export const dueWhen = (days: number) =>
  days < 0 ? t(`quá hạn ${-days} ngày`, en`${plural(-days, "day")} overdue`) : days === 0 ? t("hôm nay", "today") : days === 1 ? t("ngày mai", "tomorrow") : t(`sau ${days} ngày`, en`in ${plural(days, "day")}`)

export const useBills = () => useQuery({ queryKey: ["bills"], queryFn: () => http.get<BillGroup[]>("/recurring-transactions/bills") })

export const useRecurring = () =>
  useQuery({
    queryKey: ["recurring"],
    queryFn: async () => (await http.get<RecurringRule[]>("/recurring-transactions")).filter((rule) => !rule.isBill),
  })

export interface CreateRuleInput {
  id: string
  description: string
  amount: number
  categoryId: string
  walletId: string
  transactionType: number
  isBill: boolean
  frequency: number
  startDate: string
  endDate?: string
}

export const useCreateRule = () => useWrite((input: CreateRuleInput) => http.post<RecurringRule>("/recurring-transactions", input))

export interface UpdateRuleInput {
  description?: string
  amount?: number
  frequency?: number
  dayOfMonth?: number
  isActive?: boolean
  /** Hạn của kỳ muốn bỏ qua. */
  skipDueDate?: string
}

export const useUpdateRule = () =>
  useWrite(({ id, input }: { id: string; input: UpdateRuleInput }) => http.put<RecurringRule>(`/recurring-transactions/${id}`, input))
export const useDeleteRule = () => useWrite((id: string) => http.delete(`/recurring-transactions/${id}`))
