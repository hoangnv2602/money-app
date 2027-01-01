"use client"

import { useQuery } from "@tanstack/react-query"
import { http } from "@/shared/lib/http"
import { t } from "@/shared/lib/i18n"
import { withQuery } from "@/shared/lib/query"
import { useWrite } from "@/shared/lib/useWrite"
import { dayInMonth, type Month } from "@/shared/utils/month"
import { systemName } from "@/shared/utils/systemNames"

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
  /** Các danh mục khác cùng chung hạn mức. */
  extraCategoryIds?: string[]
  /** Ngân sách cho mọi danh mục chưa có ngân sách riêng trong cùng kỳ. */
  isRemaining?: boolean
}

/** Tên cho người dùng nhận ra: một danh mục thì gọi theo danh mục, còn lại theo tên ngân sách. */
export const budgetName = (budget: Budget) =>
  budget.isRemaining
    ? t("Các danh mục còn lại", "Remaining categories")
    : budget.extraCategoryIds?.length
      ? budget.name.split(", ").map(systemName).join(", ")
      : systemName(budget.categoryName ?? budget.name)

export const isOverall = (budget: Budget) => !budget.categoryId && !budget.isRemaining

/**
 * Ngân sách đang chạy trong tháng. Tháng này thì lấy theo hôm nay để ngân sách tuần ra đúng
 * tuần đang sống; tháng khác thì lấy giữa tháng, giống app.
 *
 * Ngày ghi bằng 0 giờ UTC: API cắt về ngày theo UTC, gửi 0 giờ Việt Nam là lùi mất một ngày.
 */
export function useBudgets(month: Month) {
  const date = `${dayInMonth(month)}T00:00:00Z`
  return useQuery({
    queryKey: ["budgets", date],
    queryFn: () => http.get<Budget[]>(withQuery("/budgets", { date })),
  })
}

export interface CreateBudgetInput {
  id: string
  name: string
  categoryId?: string
  extraCategoryIds?: string[]
  isRemaining?: boolean
  currency: string
  amount: number
  periodType: number
  referenceDate?: string
  monthStartDay: number
  startDate?: string
  endDate?: string
  isRecurring: boolean
}

export const useCreateBudget = () => useWrite((input: CreateBudgetInput) => http.post<Budget>("/budgets", input))
export const useUpdateBudget = () =>
  useWrite(({ id, input }: { id: string; input: { amount: number; isRecurring: boolean } }) => http.put<Budget>(`/budgets/${id}`, input))
export const useDeleteBudget = (id: string) => useWrite<void, unknown>(() => http.delete(`/budgets/${id}`))
