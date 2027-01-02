"use client"

import { Plus } from "lucide-react"
import { useState } from "react"
import { useCategories } from "@/modules/categories"
import { EditButton } from "@/shared/components/FormDialog"
import { MonthNav, useUrlFilters } from "@/shared/components/MonthNav"
import { PageHeader } from "@/shared/components/PageHeader"
import { Card, CardTitle, Empty, QueryView } from "@/shared/components/states"
import { en, t } from "@/shared/lib/i18n"
import { Button } from "@/shared/ui/button"
import { monthLabel } from "@/shared/utils/month"
import { BudgetDialog } from "./BudgetDialog"
import { BudgetOverall } from "./BudgetOverall"
import { BudgetRow } from "./BudgetRow"
import { budgetName, isOverall, useBudgets, type Budget } from "./budgets.api"

export function BudgetsPage() {
  const { month, set } = useUrlFilters()
  const query = useBudgets(month)
  const { data: categories } = useCategories()
  const [editing, setEditing] = useState<{ budget?: Budget } | null>(null)

  return (
    <>
      <PageHeader title={t("Ngân sách", "Budget")}>
        <MonthNav month={month} onChange={(key) => set({ month: key })} />
        <Button className="h-11" onClick={() => setEditing({})}>
          <Plus /> {t("Thêm ngân sách", "Add budget")}
        </Button>
      </PageHeader>
      <QueryView query={query}>
        {(budgets) => {
          if (budgets.length === 0) {
            return (
              <Card>
                <Empty>{t(`Không có ngân sách nào trong tháng ${month.month}/${month.year}. Ngân sách lặp lại chỉ được tạo khi tới kỳ mới.`, en`No budgets in ${monthLabel(month)}. Repeating budgets are only created when the new period starts.`)}</Empty>
              </Card>
            )
          }
          // Ngân sách tổng gồm mọi danh mục nên đứng riêng, không lẫn vào danh sách để khỏi bị cộng thêm.
          const overall = budgets.filter(isOverall)
          const byCategory = budgets.filter((budget) => !isOverall(budget))

          return (
            <div className="flex flex-col gap-6">
              {overall.length > 0 && (
                <div className="grid gap-6 lg:grid-cols-2">
                  {overall.map((budget) => (
                    <BudgetOverall key={budget.id} budget={budget} onEdit={() => setEditing({ budget })} />
                  ))}
                </div>
              )}
              {byCategory.length > 0 && (
                <Card>
                  <CardTitle>{t("Theo danh mục", "By category")}</CardTitle>
                  <ul className="grid gap-x-10 gap-y-6 lg:grid-cols-2">
                    {byCategory.map((budget) => (
                      <li key={budget.id} className="flex items-start gap-1">
                        <div className="min-w-0 flex-1">
                          <BudgetRow budget={budget} category={categories?.find((c) => c.id === budget.categoryId)} />
                        </div>
                        <EditButton label={t(`Sửa ngân sách ${budgetName(budget)}`, en`Edit ${budgetName(budget)} budget`)} onClick={() => setEditing({ budget })} />
                      </li>
                    ))}
                  </ul>
                </Card>
              )}
              <p className="text-xs text-muted">
                {t("Ngân sách của danh mục cha tính cả khoản chi ở danh mục con. Ngân sách “các danh mục còn lại” chỉ tính danh mục chưa có ngân sách riêng trong cùng kỳ. Khoản ghi trước cho những ngày tới chưa tính.", "A parent category's budget includes spending in its subcategories. A “remaining categories” budget only counts categories without their own budget for the same period. Transactions dated in the future aren't counted yet.")}
              </p>
            </div>
          )
        }}
      </QueryView>
      {editing && <BudgetDialog existing={editing.budget} month={month} onClose={() => setEditing(null)} />}
    </>
  )
}
