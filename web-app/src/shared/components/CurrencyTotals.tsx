import { formatMoney } from "@/shared/utils/money"

export interface CurrencyTotal {
  currency: string
  income: number
  expense: number
}

/** Mỗi loại tiền một cụm, không cộng lẫn. */
export function CurrencyTotals({ totals, incomeLabel, expenseLabel }: { totals: CurrencyTotal[]; incomeLabel: string; expenseLabel: string }) {
  const lines = totals.flatMap(({ currency, income, expense }) => [
    { key: `${currency}-in`, label: incomeLabel, amount: income, currency, tone: "text-income" },
    { key: `${currency}-out`, label: expenseLabel, amount: expense, currency, tone: "text-expense" },
  ])
  return (
    <dl className="flex flex-col gap-1.5">
      {lines
        .filter((line) => line.amount > 0)
        .map((line) => (
          <div key={line.key} className="flex flex-wrap justify-between gap-x-3 text-sm">
            <dt className="text-muted">{line.label}</dt>
            <dd className={`font-bold ${line.tone}`}>{formatMoney(line.amount, line.currency)}</dd>
          </div>
        ))}
    </dl>
  )
}
