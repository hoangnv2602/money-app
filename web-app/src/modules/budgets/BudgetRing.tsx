import { CalendarDays } from "lucide-react"
import { EditButton } from "@/shared/components/FormDialog"
import { Card } from "@/shared/components/states"
import { en, plural, t } from "@/shared/lib/i18n"
import { formatMoney } from "@/shared/utils/money"
import { dayKey } from "@/shared/utils/month"
import type { Budget } from "./budgets.api"
import { budgetName } from "./budgets.api"

const RADIUS = 46
const LENGTH = 2 * Math.PI * RADIUS

/** Số ngày còn lại tính cả hôm nay. Kỳ không chứa hôm nay thì không có gì để đếm. */
function daysLeft(budget: Budget) {
  const today = dayKey(new Date())
  const end = budget.endDate.slice(0, 10)
  if (today < budget.startDate.slice(0, 10) || today > end) return null
  return Math.round((Date.parse(end) - Date.parse(today)) / 86_400_000) + 1
}

/** Thẻ vòng tròn của màn Ngân sách bên app, dành cho ngân sách tổng. */
export function BudgetRing({ budget, onEdit }: { budget: Budget; onEdit: () => void }) {
  const over = budget.remainingAmount < 0
  const days = daysLeft(budget)
  const share = Math.min(1, Math.max(0, budget.usagePercent / 100))

  return (
    <Card>
      <div className="flex items-center gap-5">
        <div className="relative size-28 shrink-0">
          <svg viewBox="0 0 100 100" aria-hidden className="size-full -rotate-90">
            <circle cx="50" cy="50" r={RADIUS} fill="none" strokeWidth="8" className="stroke-border" />
            <circle
              cx="50"
              cy="50"
              r={RADIUS}
              fill="none"
              strokeWidth="8"
              strokeLinecap="round"
              strokeDasharray={`${share * LENGTH} ${LENGTH}`}
              className={share === 0 ? "stroke-transparent" : over ? "stroke-expense" : "stroke-primary"}
            />
          </svg>
          <div className="absolute inset-0 flex flex-col items-center justify-center">
            <span className="text-xl font-bold">{Math.round(budget.usagePercent)}%</span>
            <span className="text-[11px] text-muted">{t("Đã chi", "Spent")}</span>
          </div>
        </div>
        <div className="min-w-0 flex-1">
          <div className="flex items-start justify-between gap-2">
          <h3 className="text-sm text-muted">{[budget.name, budget.walletName].filter(Boolean).join(" • ")}</h3>
          <span className="-mt-2 -me-2"><EditButton label={t(`Sửa ngân sách ${budget.name}`, en`Edit ${budgetName(budget)} budget`)} onClick={onEdit} /></span>
          </div>
          <p className="mb-2 text-xl font-bold wrap-anywhere">{formatMoney(budget.amount, budget.currency)}</p>
          <dl className="flex flex-col gap-1 text-sm">
            <div className="flex flex-wrap justify-between gap-x-3">
              <dt className="text-muted">{t("Đã chi", "Spent")}</dt>
              <dd className="font-bold text-expense">{formatMoney(budget.spentAmount, budget.currency)}</dd>
            </div>
            <div className="flex flex-wrap justify-between gap-x-3">
              <dt className="text-muted">{over ? t("Vượt", "Over") : t("Còn lại", "Left")}</dt>
              <dd className={`font-bold ${over ? "text-expense" : "text-income"}`}>
                {formatMoney(Math.abs(budget.remainingAmount), budget.currency)}
              </dd>
            </div>
          </dl>
        </div>
      </div>
      {days !== null && (
        <p className="mt-4 inline-flex items-center gap-1.5 rounded-lg bg-primary/10 px-3 py-2 text-sm font-bold text-primary">
          <CalendarDays aria-hidden className="size-4" /> {t(`Còn ${days} ngày`, en`${plural(days, "day")} left`)}
        </p>
      )}
    </Card>
  )
}
