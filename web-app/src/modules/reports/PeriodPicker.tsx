"use client"

import { ChevronLeft, ChevronRight } from "lucide-react"
import { t } from "@/shared/lib/i18n"
import { Input, Select } from "@/shared/ui/field"
import { formatDay, monthKey, shiftMonth, type Month } from "@/shared/utils/month"
import { startOf, type PeriodUnit, type ReportPeriod } from "./reportPeriod"

const UNITS: { value: PeriodUnit; label: string }[] = [
  { value: "month", label: t("Theo tháng", "Monthly") },
  { value: "quarter", label: t("Theo quý", "Quarterly") },
  { value: "year", label: t("Theo năm", "Yearly") },
  { value: "custom", label: t("Tự chọn ngày", "Custom dates") },
]
const STEP = { month: 1, quarter: 3, year: 12 }

export function PeriodPicker({
  unit,
  month,
  period,
  onChange,
}: {
  unit: PeriodUnit
  month: Month
  period: ReportPeriod
  onChange: (changes: Record<string, string | null>) => void
}) {
  const button = "rounded-lg p-2 hover:bg-subtle"
  const move = (by: number) => unit !== "custom" && onChange({ month: monthKey(shiftMonth(startOf(unit, month), by * STEP[unit])) })

  return (
    <>
      <Select
        aria-label={t("Chia theo", "Group by")}
        className="w-auto"
        value={unit}
        onChange={(event) =>
          onChange(
            event.target.value === "custom"
              ? { by: "custom", from: period.from, to: period.to }
              : { by: event.target.value === "month" ? null : event.target.value, from: null, to: null },
          )
        }
      >
        {UNITS.map((item) => (
          <option key={item.value} value={item.value}>
            {item.label}
          </option>
        ))}
      </Select>
      {unit === "custom" ? (
        <div className="flex items-center gap-2">
          {/* Xoá trắng ô ngày thì bỏ qua, giữ khoảng đang xem. */}
          <Input
            type="date"
            aria-label={t("Từ ngày", "From")}
            value={period.from}
            max={period.to}
            onChange={({ target }) => target.value && onChange({ from: target.value, to: target.value > period.to ? target.value : period.to })}
          />
          <Input
            type="date"
            aria-label={t("Đến ngày", "To")}
            value={period.to}
            min={period.from}
            onChange={({ target }) => target.value && onChange({ to: target.value, from: target.value < period.from ? target.value : period.from })}
          />
        </div>
      ) : (
        <div className="flex h-11 items-center rounded-xl bg-card px-1 shadow-card">
          <button type="button" aria-label={t("Kỳ trước", "Previous period")} className={button} onClick={() => move(-1)}>
            <ChevronLeft className="size-4" />
          </button>
          <span aria-live="polite" className="min-w-32 text-center text-sm font-bold">
            {period.label}
            {month.startDay > 1 && (
              <span className="block text-[11px] leading-3 font-normal text-muted">
                {formatDay(period.from)} - {formatDay(period.to)}
              </span>
            )}
          </span>
          <button type="button" aria-label={t("Kỳ sau", "Next period")} className={button} onClick={() => move(1)}>
            <ChevronRight className="size-4" />
          </button>
        </div>
      )}
    </>
  )
}
