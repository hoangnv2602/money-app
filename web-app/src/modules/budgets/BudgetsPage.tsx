"use client"

import { Plus } from "lucide-react"
import { useState } from "react"
import { useCategories } from "@/modules/categories"
import { EditButton } from "@/shared/components/FormDialog"
import { MonthNav, useUrlFilters } from "@/shared/components/MonthNav"
import { PageHeader } from "@/shared/components/PageHeader"
import { Card, CardTitle, Empty, QueryView } from "@/shared/components/states"
import { Button } from "@/shared/ui/button"
import { BudgetDialog } from "./BudgetDialog"
import { BudgetRing } from "./BudgetRing"
import { BudgetRow } from "./BudgetRow"
import { useBudgets, type Budget } from "./budgets.api"

export function BudgetsPage() {
  const { month, set } = useUrlFilters()
  const query = useBudgets(month)
  const { data: categories } = useCategories()
  const [editing, setEditing] = useState<{ budget?: Budget } | null>(null)

  return (
    <>
      <PageHeader title="Ngân sách">
        <MonthNav month={month} onChange={(key) => set({ month: key })} />
        <Button className="h-11" onClick={() => setEditing({})}>
          <Plus /> Thêm ngân sách
        </Button>
      </PageHeader>
      <QueryView query={query}>
        {(budgets) => {
          if (budgets.length === 0) {
            return (
              <Card>
                <Empty>
                  Không có ngân sách nào trong tháng {month.month}/{month.year}. Ngân sách lặp lại chỉ được tạo khi tới kỳ mới.
                </Empty>
              </Card>
            )
          }
          // Ngân sách tổng gồm mọi danh mục nên đứng riêng, không lẫn vào danh sách để khỏi bị cộng thêm.
          const overall = budgets.filter((budget) => !budget.categoryId)
          const byCategory = budgets.filter((budget) => budget.categoryId)

          return (
            <div className="flex flex-col gap-6">
              {overall.length > 0 && (
                <div className="grid gap-6 lg:grid-cols-2">
                  {overall.map((budget) => (
                    <BudgetRing key={budget.id} budget={budget} onEdit={() => setEditing({ budget })} />
                  ))}
                </div>
              )}
              {byCategory.length > 0 && (
                <Card>
                  <CardTitle>Theo danh mục</CardTitle>
                  <ul className="grid gap-x-10 gap-y-6 lg:grid-cols-2">
                    {byCategory.map((budget) => (
                      <li key={budget.id} className="flex items-start gap-1">
                        <div className="min-w-0 flex-1">
                          <BudgetRow budget={budget} category={categories?.find((c) => c.id === budget.categoryId)} />
                        </div>
                        <EditButton label={`Sửa ngân sách ${budget.categoryName ?? budget.name}`} onClick={() => setEditing({ budget })} />
                      </li>
                    ))}
                  </ul>
                </Card>
              )}
              <p className="text-xs text-muted">
                Ngân sách của danh mục cha tính cả khoản chi ở danh mục con. Khoản ghi trước cho những ngày tới chưa tính.
              </p>
            </div>
          )
        }}
      </QueryView>
      {editing && <BudgetDialog existing={editing.budget} month={month} onClose={() => setEditing(null)} />}
    </>
  )
}
