import { dayKey, formatDay, type Month } from "../../shared/utils/month.ts"
import { monthName, t } from "../../shared/lib/i18n.ts"

export type PeriodUnit = "month" | "quarter" | "year" | "custom"

/** Ngày viết dạng "2026-12-31". */
export interface ReportPeriod {
  from: string
  /** Gồm cả ngày này. */
  to: string
  label: string
  /** Mốc chia nhỏ kỳ đang xem, và mốc của vài kỳ liên tiếp kết thúc ở kỳ này. N mốc là N-1 cột. */
  parts: string[]
  trend: string[]
  partUnit: "day" | "week" | "month" | "year"
}

const MONTHS = { month: 1, quarter: 3, year: 12 } as const
const TREND = { month: 6, quarter: 4, year: 5 } as const
const addDays = (day: string, by: number) => {
  const [year, month, date] = day.split("-").map(Number)
  return dayKey(new Date(year, month - 1, date + by))
}

const addMonths = (day: string, by: number) => {
  const [year, month, date] = day.split("-").map(Number)
  // Cắt về ngày cuối tháng: 31/1 cộng một tháng là 28/2, để Date tự tính thì nhảy sang tháng 3.
  const last = new Date(year, month + by, 0).getDate()
  return dayKey(new Date(year, month - 1 + by, Math.min(date, last)))
}

/** Các mốc từ `from` tới `end` (không gồm), mốc cuối luôn là `end`. */
function cut(from: string, end: string, next: (index: number) => string): string[] {
  const dates = [from]
  for (let index = 1; ; index++) {
    const date = next(index)
    if (date >= end) break
    dates.push(date)
  }
  return [...dates, end]
}

const weeks = (from: string, end: string) => cut(from, end, (index) => addDays(from, index * 7))
const months = (from: string, end: string) => cut(from, end, (index) => addMonths(from, index))

/** Tháng đầu của quý hoặc năm chứa tháng đang xem. */
export function startOf(unit: PeriodUnit, month: Month): Month {
  if (unit === "quarter") return { ...month, month: month.month - ((month.month - 1) % 3) }
  return unit === "year" ? { ...month, month: 1 } : month
}

export function reportPeriod(unit: Exclude<PeriodUnit, "custom">, current: Month): ReportPeriod {
  const first = startOf(unit, current)
  const length = MONTHS[unit]
  const from = dayKey(new Date(first.year, first.month - 1, first.startDay))
  const end = addMonths(from, length)
  return {
    from,
    to: addDays(end, -1),
    label: unit === "month" ? t(`Tháng ${first.month}/${first.year}`, `${monthName(first.month)} ${first.year}`) : unit === "quarter" ? t(`Quý ${(first.month - 1) / 3 + 1}/${first.year}`, `Q${(first.month - 1) / 3 + 1} ${first.year}`) : t(`Năm ${first.year}`, `${first.year}`),
    parts: unit === "month" ? weeks(from, end) : months(from, end),
    partUnit: unit === "month" ? "week" : "month",
    trend: Array.from({ length: TREND[unit] + 1 }, (_, index) => addMonths(from, (index + 1 - TREND[unit]) * length)),
  }
}

export function customPeriod(from: string, to: string): ReportPeriod {
  const end = addDays(to, 1)
  const span = (Date.parse(end) - Date.parse(from)) / 86_400_000
  const partUnit = span <= 14 ? "day" : span <= 92 ? "week" : span <= 1100 ? "month" : "year"
  return {
    from,
    to,
    label: `${formatDay(from)} - ${formatDay(to)}`,
    parts: {
      day: () => cut(from, end, (index) => addDays(from, index)),
      week: () => weeks(from, end),
      month: () => months(from, end),
      year: () => cut(from, end, (index) => addMonths(from, index * 12)),
    }[partUnit](),
    partUnit,
    trend: [],
  }
}

/** Trục tròn số: 0 / 500k / 1tr thay vì 0 / 437.250. */
export function niceMax(value: number): number {
  if (value <= 0) return 1
  const unit = 10 ** Math.floor(Math.log10(value))
  return [1, 2, 3, 5, 10].map((step) => step * unit).find((step) => step >= value)!
}
