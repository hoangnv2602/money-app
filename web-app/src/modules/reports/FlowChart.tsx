"use client"

import { useState } from "react"
import { t } from "@/shared/lib/i18n"
import { cn } from "@/shared/utils/cn"
import { formatAverage, formatCompact, formatMoney } from "@/shared/utils/money"
import { formatDay } from "@/shared/utils/month"
import { niceMax } from "./reportPeriod"
import type { CashFlow } from "./reports.api"

type Side = "income" | "expense"
const SIDES = { income: { label: t("Thu", "Income"), color: "bg-chart-income" }, expense: { label: t("Chi", "Expense"), color: "bg-chart-expense" } } as const

const spanOf = ({ from, to }: { from: string; to: string }) => (from === to ? formatDay(from) : `${formatDay(from)} - ${formatDay(to)}`)

/**
 * Cột thu hướng lên, cột chi hướng xuống: người mù màu không phân biệt được xanh với đỏ nên vị trí phải nói
 * thay màu. `only` là khi xem một danh mục, chỉ có một chiều.
 */
export function FlowChart({
  flow,
  only,
  shortLabel,
  averageLabel,
}: {
  flow: CashFlow
  only?: Side
  shortLabel: (from: string) => string
  averageLabel: string
}) {
  const [active, setActive] = useState<number | null>(null)
  const { periods, currency } = flow
  const sides: Side[] = only ? [only] : ["income", "expense"]
  const max = niceMax(Math.max(...periods.flatMap((period) => sides.map((side) => period[side]))))
  const every = Math.ceil(periods.length / 8)
  const shown = active === null ? undefined : periods[active]
  const axis = (value: number) => formatCompact(value).replace(/^[+-]/, "")

  return (
    <div>
      <dl className="mb-4 flex min-h-10 flex-wrap items-end gap-x-6 gap-y-1 text-sm" aria-live="polite">
        <div className="w-full text-xs text-muted">{shown ? spanOf(shown) : averageLabel}</div>
        {sides.map((side) => (
          <div key={side} className="flex items-center gap-2">
            <dt className="flex items-center gap-1.5 text-muted">
              <span aria-hidden className={cn("size-2.5 rounded-xs", SIDES[side].color)} />
              {SIDES[side].label}
            </dt>
            <dd className="font-bold">{shown ? formatMoney(shown[side], currency) : formatAverage(side === "income" ? flow.averageIncome : flow.averageExpense, currency)}</dd>
          </div>
        ))}
      </dl>
      <div className="flex gap-2" onMouseLeave={() => setActive(null)}>
        <div aria-hidden className="flex w-10 shrink-0 flex-col text-end text-[11px] leading-none text-muted">
          {sides.map((side, index) => (
            <div key={side} className={cn("relative h-24", index === 1 && "h-24")}>
              {side === "income" || only ? (
                <span className="absolute top-0 end-0">{axis(max)}</span>
              ) : (
                <span className="absolute end-0 bottom-0">{axis(max)}</span>
              )}
              {index === 0 && <span className="absolute end-0 -bottom-1.5">0</span>}
            </div>
          ))}
        </div>
        <div className="relative flex min-w-0 flex-1">
          {/* Đường kẻ nằm dưới cột. */}
          <div aria-hidden className="pointer-events-none absolute inset-x-0 top-0 border-t" />
          <div aria-hidden className="pointer-events-none absolute inset-x-0 top-24 z-10 border-t border-muted" />
          {!only && <div aria-hidden className="pointer-events-none absolute inset-x-0 top-48 border-t" />}
          {periods.map((period, index) => (
            <button
              key={period.from}
              type="button"
              aria-label={`${spanOf(period)}: ${sides.map((side) => `${SIDES[side].label.toLowerCase()} ${formatMoney(period[side], currency)}`).join(", ")}`}
              onMouseEnter={() => setActive(index)}
              onFocus={() => setActive(index)}
              onBlur={() => setActive(null)}
              onClick={() => setActive(index)}
              className={cn("flex min-w-0 flex-1 flex-col items-center rounded-lg", active === index && "bg-subtle")}
            >
              {sides.map((side, order) => (
                <span key={side} className={cn("flex h-24 w-full justify-center px-px", order === 0 ? "items-end" : "items-start")}>
                  <span
                    className={cn("w-full max-w-6", SIDES[side].color, order === 0 ? "rounded-t" : "rounded-b")}
                    // Có phát sinh mà nhỏ quá thì vẫn phải thấy một vạch.
                    style={{ height: period[side] > 0 ? `max(2px, ${(period[side] / max) * 100}%)` : 0 }}
                  />
                </span>
              ))}
              <span className="mt-1.5 h-4 text-[11px] leading-4 whitespace-nowrap text-muted">{index % every === 0 ? shortLabel(period.from) : ""}</span>
            </button>
          ))}
        </div>
      </div>
      <details className="mt-3 text-sm">
        <summary className="cursor-pointer text-xs text-muted">{t("Xem dạng bảng", "View as table")}</summary>
        <div className="mt-2 overflow-x-auto">
          <table className="w-full text-start text-xs">
            <thead className="text-muted">
              <tr>
                <th className="py-1.5 pe-3 font-medium">{t("Thời gian", "Period")}</th>
                {sides.map((side) => (
                  <th key={side} className="py-1.5 ps-3 text-end font-medium">
                    {SIDES[side].label}
                  </th>
                ))}
              </tr>
            </thead>
            <tbody>
              {periods.map((period) => (
                <tr key={period.from} className="border-t">
                  <td className="py-1.5 pe-3">{spanOf(period)}</td>
                  {sides.map((side) => (
                    <td key={side} className="py-1.5 ps-3 text-end tabular-nums">
                      {formatMoney(period[side], currency)}
                    </td>
                  ))}
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </details>
    </div>
  )
}
