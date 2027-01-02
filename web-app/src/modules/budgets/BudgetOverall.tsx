import { EditButton } from "@/shared/components/FormDialog"
import { Card, ProgressBar } from "@/shared/components/states"
import { en, plural, t } from "@/shared/lib/i18n"
import { formatMoney } from "@/shared/utils/money"
import { dayKey } from "@/shared/utils/month"
import type { Budget } from "./budgets.api"
import { budgetName } from "./budgets.api"

/** Số ngày còn lại tính cả hôm nay. Kỳ không chứa hôm nay thì không có gì để đếm. */
function daysLeft(budget: Budget) {
  const today = dayKey(new Date())
  const end = budget.endDate.slice(0, 10)
  if (today < budget.startDate.slice(0, 10) || today > end) return null
  return Math.round((Date.parse(end) - Date.parse(today)) / 86_400_000) + 1
}

/** Phần kỳ đã trôi qua, tính cả hôm nay. */
function elapsed(budget: Budget, left: number) {
  const total = Math.round((Date.parse(budget.endDate.slice(0, 10)) - Date.parse(budget.startDate.slice(0, 10))) / 86_400_000) + 1
  return ((total - left + 1) / total) * 100
}

/** Thẻ ngân sách tổng: số còn lại là số chính, vạch trên thanh là hôm nay. Giống màn Ngân sách bên app. */
export function BudgetOverall({ budget, onEdit }: { budget: Budget; onEdit: () => void }) {
  const over = budget.remainingAmount < 0
  const days = daysLeft(budget)
  const today = days === null ? null : elapsed(budget, days)
  const name = budgetName(budget)
  const color = over ? "var(--expense)" : today !== null && budget.usagePercent > today ? "#f59e0b" : "var(--chart-income)"

  return (
    <Card>
      <div className="flex items-start justify-between gap-2">
        <h3 className="text-sm text-muted">{[name, budget.walletName].filter(Boolean).join(" • ")}</h3>
        <span className="-mt-2 -me-2"><EditButton label={t(`Sửa ngân sách ${budget.name}`, en`Edit ${name} budget`)} onClick={onEdit} /></span>
      </div>
      <p className="text-sm text-muted">{over ? t("Vượt", "Over") : t("Còn lại", "Left")}</p>
      <p className={`text-3xl font-bold wrap-anywhere ${over ? "text-expense" : ""}`}>{formatMoney(Math.abs(budget.remainingAmount), budget.currency)}</p>
      {days !== null && <p className="text-sm text-muted">{t(`Còn ${days} ngày`, en`${plural(days, "day")} left`)}</p>}
      <div className="my-4 flex items-center gap-3">
        <div className="relative flex-1">
          <ProgressBar percent={budget.usagePercent} color={color} label={t(`Đã chi của ngân sách ${name}`, en`Spent from the ${name} budget`)} />
          {today !== null && <span aria-hidden className="absolute -inset-y-1 w-0.5 rounded bg-foreground" style={{ insetInlineStart: `calc(${today}% - 2px)` }} />}
        </div>
        <span className="text-sm font-bold">{Math.round(budget.usagePercent)}%</span>
      </div>
      <dl className="flex flex-col gap-1.5 text-sm">
        <div className="flex flex-wrap justify-between gap-x-3">
          <dt className="text-muted">{t("Đã chi", "Spent")}</dt>
          <dd className="font-bold">{formatMoney(budget.spentAmount, budget.currency)}</dd>
        </div>
        <div className="flex flex-wrap justify-between gap-x-3">
          <dt className="text-muted">{t("Hạn mức", "Limit")}</dt>
          <dd className="font-bold">{formatMoney(budget.amount, budget.currency)}</dd>
        </div>
      </dl>
    </Card>
  )
}
