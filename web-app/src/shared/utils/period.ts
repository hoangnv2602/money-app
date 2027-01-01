import { formatDay, monthLabel, shortDay } from "./month.ts"
import { en, t } from "../lib/i18n.ts"

/** Trùng số với `BudgetPeriodType` bên api/. */
export const PeriodType = { Week: 1, Month: 2, Quarter: 3, Year: 4, Custom: 5 } as const

const MONTHS: Record<number, number> = { [PeriodType.Month]: 1, [PeriodType.Quarter]: 3, [PeriodType.Year]: 12 }

// Tính bằng UTC cho khớp server: kỳ ngân sách là ngày trên lịch, không phải mốc giờ.
const parse = (day: string) => new Date(`${day}T00:00:00Z`)
const format = (date: Date) => date.toISOString().slice(0, 10)

/** Kỳ chứa `day`, cùng cách chia với `BudgetService.ResolvePeriod`. Chỉ để xem trước, server mới quyết định. */
export function periodRange(type: number, day: string, monthStartDay: number): { start: string; end: string } {
  const date = parse(day)
  if (type === PeriodType.Week) {
    date.setUTCDate(date.getUTCDate() - ((date.getUTCDay() + 6) % 7))
    const start = format(date)
    date.setUTCDate(date.getUTCDate() + 6)
    return { start, end: format(date) }
  }
  if (type === PeriodType.Month) {
    const first = date.getUTCMonth() - (date.getUTCDate() < monthStartDay ? 1 : 0)
    return {
      start: format(new Date(Date.UTC(date.getUTCFullYear(), first, monthStartDay))),
      end: format(new Date(Date.UTC(date.getUTCFullYear(), first + 1, monthStartDay - 1))),
    }
  }
  const size = MONTHS[type]
  const first = Math.floor(date.getUTCMonth() / size) * size
  return {
    start: format(new Date(Date.UTC(date.getUTCFullYear(), first, 1))),
    end: format(new Date(Date.UTC(date.getUTCFullYear(), first + size, 0))),
  }
}

/** Ngày đầu của kỳ liền trước (-1) hoặc liền sau (+1). */
export function shiftPeriod(type: number, day: string, by: number, monthStartDay: number): string {
  const date = parse(periodRange(type, day, monthStartDay).start)
  if (type === PeriodType.Week) date.setUTCDate(date.getUTCDate() + 7 * by)
  else date.setUTCMonth(date.getUTCMonth() + MONTHS[type] * by)
  return format(date)
}

export function periodLabel(type: number, day: string, monthStartDay: number): string {
  const { start, end } = periodRange(type, day, monthStartDay)
  const [year, month] = start.split("-").map(Number)
  if (type === PeriodType.Quarter) return t(`Quý ${(month + 2) / 3}/${year}`, en`Q${(month + 2) / 3} ${year}`)
  if (type === PeriodType.Year) return t(`Năm ${year}`, en`${year}`)
  const span = `${shortDay(start)} - ${formatDay(end)}`
  if (type !== PeriodType.Month) return span
  return monthStartDay === 1 ? monthLabel({ year, month }) : `${monthLabel({ year, month })} (${span})`
}
