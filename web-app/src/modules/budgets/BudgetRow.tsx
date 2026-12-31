import { CategoryIcon, type Category } from "@/modules/categories"
import { ProgressBar } from "@/shared/components/states"
import { formatMoney } from "@/shared/utils/money"
import type { Budget } from "./budgets.api"

const day = (text: string) => {
  const [, month, date] = text.slice(0, 10).split("-")
  return `${date}/${month}`
}

export function BudgetRow({ budget, category }: { budget: Budget; category?: Category }) {
  const over = budget.remainingAmount < 0
  // Màu nền thanh, sáng hơn màu chữ cùng nghĩa: chữ cần tương phản, thanh thì không.
  const color = over ? "#ef4444" : budget.usagePercent >= 80 ? "#f59e0b" : "#22c55e"
  const name = budget.categoryName ?? budget.name

  return (
    <div className="flex gap-3">
      <CategoryIcon icon={category?.icon} color={category?.color} />
      <div className="flex min-w-0 flex-1 flex-col gap-2">
        <div className="flex flex-wrap items-baseline justify-between gap-x-3">
          <span className="font-medium">{name}</span>
          <span className="text-sm">
            <b>{formatMoney(budget.spentAmount, budget.currency)}</b>
            <span className="text-muted"> / {formatMoney(budget.amount, budget.currency)}</span>
          </span>
        </div>
        <ProgressBar percent={budget.usagePercent} color={color} label={`Đã chi của ngân sách ${name}`} />
        <div className="flex flex-wrap justify-between gap-x-3 text-xs text-muted">
          <span>
            {[`${budget.periodTypeName}, ${day(budget.startDate)} - ${day(budget.endDate)}`, budget.walletName].filter(Boolean).join(" • ")}
          </span>
          <span className={over ? "font-medium text-expense" : undefined}>
            {over ? "Vượt" : "Còn"} {formatMoney(Math.abs(budget.remainingAmount), budget.currency)}
          </span>
        </div>
      </div>
    </div>
  )
}
