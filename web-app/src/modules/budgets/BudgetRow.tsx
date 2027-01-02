import { AppIcon, CategoryIcon, type Category } from "@/modules/categories"
import { ProgressBar } from "@/shared/components/states"
import { en, t } from "@/shared/lib/i18n"
import { formatMoney } from "@/shared/utils/money"
import { shortDay } from "@/shared/utils/month"
import { budgetName, type Budget } from "./budgets.api"

const day = (text: string) => shortDay(text.slice(0, 10))

export function BudgetRow({ budget, category }: { budget: Budget; category?: Category }) {
  const over = budget.remainingAmount < 0
  // Màu nền thanh, sáng hơn màu chữ cùng nghĩa: chữ cần tương phản, thanh thì không.
  const color = over ? "var(--expense)" : budget.usagePercent >= 75 ? "#f59e0b" : "var(--chart-income)"
  const name = budgetName(budget)

  return (
    <div className="flex gap-3">
      {category ? <CategoryIcon icon={category.icon} name={category.name} color={category.color} /> : <AppIcon name="budget" />}
      <div className="flex min-w-0 flex-1 flex-col gap-2">
        <div className="flex flex-wrap items-baseline justify-between gap-x-3">
          <span className="font-medium">{name}</span>
          <span className="text-sm">
            <b>{formatMoney(budget.spentAmount, budget.currency)}</b>
            <span className="text-muted"> / {formatMoney(budget.amount, budget.currency)}</span>
          </span>
        </div>
        <ProgressBar percent={budget.usagePercent} color={color} label={t(`Đã chi của ngân sách ${name}`, en`Spent from the ${name} budget`)} />
        <div className="flex flex-wrap justify-between gap-x-3 text-xs text-muted">
          <span>
            {[`${budget.periodTypeName}, ${day(budget.startDate)} - ${day(budget.endDate)}`, budget.walletName].filter(Boolean).join(" • ")}
          </span>
          <span className={over ? "font-medium text-expense" : undefined}>
            {over ? t("Vượt", "Over") : t("Còn", "Left")} {formatMoney(Math.abs(budget.remainingAmount), budget.currency)}
          </span>
        </div>
      </div>
    </div>
  )
}
