import { language, LOCALE } from "../lib/i18n.ts"

/**
 * Tháng đang xem, viết trên địa chỉ trang dạng "2026-12". `month` từ 1 tới 12.
 *
 * `startDay` đi kèm trong tháng chứ không để riêng: chỗ nào cầm tháng là cầm luôn ngày bắt đầu, không thể
 * quên. Tháng gọi tên theo ngày đầu: 25/12 - 24/1 là tháng 12.
 */
export interface Month {
  year: number
  month: number
  startDay: number
}

/** Tháng nào cũng có ngày 28; từ 29 trở đi thì tháng 2 không có. */
export const MAX_START_DAY = 28

const monthOf = (date: Date, startDay: number): Month => ({ year: date.getFullYear(), month: date.getMonth() + 1, startDay })

export const currentMonth = (startDay: number, now = new Date()): Month =>
  monthOf(new Date(now.getFullYear(), now.getMonth() - (now.getDate() < startDay ? 1 : 0), 1), startDay)

export function parseMonth(text: string | null, startDay: number, now = new Date()): Month {
  const match = /^(\d{4})-(0[1-9]|1[0-2])$/.exec(text ?? "")
  return match ? { year: Number(match[1]), month: Number(match[2]), startDay } : currentMonth(startDay, now)
}

export const monthKey = ({ year, month }: Pick<Month, "year" | "month">) => `${year}-${String(month).padStart(2, "0")}`

export const shiftMonth = ({ year, month, startDay }: Month, by: number): Month => monthOf(new Date(year, month - 1 + by, 1), startDay)

/** Đầu tháng tới giây cuối tháng theo giờ của máy, gửi đi bằng UTC. */
export function monthRange({ year, month, startDay }: Month) {
  return {
    startDate: new Date(year, month - 1, startDay).toISOString(),
    endDate: new Date(year, month, startDay, 0, 0, -1).toISOString(),
  }
}

/** "25/12 - 24/1", hoặc null khi tháng trùng với tháng trên lịch. */
export function monthSpan({ year, month, startDay }: Month): string | null {
  if (startDay === 1) return null
  const last = new Date(year, month, startDay - 1)
  return `${plainDay.format(new Date(year, month - 1, startDay))} - ${plainDay.format(last)}`
}

/** Ngày theo giờ của máy, dạng ô chọn ngày của trình duyệt cần: "2026-12-31". */
export const dayKey = (date: Date) => `${monthKey(monthOf(date, 1))}-${String(date.getDate()).padStart(2, "0")}`

/** Ngày đại diện cho tháng: hôm nay nếu đang ở tháng đó, không thì một ngày giữa tháng. */
export const dayInMonth = (month: Month, now = new Date()) =>
  dayKey(monthKey(month) === monthKey(currentMonth(month.startDay, now)) ? now : new Date(month.year, month.month - 1, month.startDay + 14))

/** Ghép ngày vừa chọn với giờ sẵn có, để sửa ngày không làm mất giờ ghi ban đầu. */
export function withDay(day: string, time: Date): Date {
  const [year, month, date] = day.split("-").map(Number)
  return new Date(year, month - 1, date, time.getHours(), time.getMinutes(), time.getSeconds())
}


const fullDay = new Intl.DateTimeFormat(LOCALE, { day: "2-digit", month: "2-digit", year: "numeric" })
const dayAndMonth = new Intl.DateTimeFormat(LOCALE, { day: "2-digit", month: "2-digit" })
const plainDay = new Intl.DateTimeFormat(LOCALE, { day: "numeric", month: "numeric" })

function dateOf(day: string): Date {
  const [year, month, date] = day.split("-").map(Number)
  return new Date(year, month - 1, date)
}

/** "2026-12-31" thành "31/12/2026", "12/31/2026", "31.12.2026"... theo cách viết của người dùng. */
export const formatDay = (day: string) => fullDay.format(dateOf(day))

/** Như `formatDay` nhưng bỏ năm: "31/12". */
export const shortDay = (day: string) => (language === "vi" ? formatDay(day).slice(0, 5) : dayAndMonth.format(dateOf(day)))

/** Không thêm số 0 ở trước: "5/1". */
export const tinyDay = (day: string) => plainDay.format(dateOf(day))

const monthAndYear = new Intl.DateTimeFormat(LOCALE, { month: "short", year: "numeric" })

/** "Tháng 12/2026", "Dec 2026". */
export const monthLabel = ({ year, month }: Pick<Month, "year" | "month">) => 
  language === "vi" ? `Tháng ${month}/${year}` : monthAndYear.format(new Date(year, month - 1, 1))

// Không có phần múi giờ thì trình duyệt hiểu là giờ máy, cùng múi giờ mà http.ts báo cho server.
export const dayStart = (day: string) => new Date(`${day}T00:00:00`).toISOString()
export const dayEnd = (day: string) => new Date(`${day}T23:59:59.999`).toISOString()

/** Các ngày trong tháng và số ô trống trước ngày 1, tuần bắt đầu từ thứ Hai. */
export function monthDays({ year, month }: Pick<Month, "year" | "month">) {
  const count = new Date(year, month, 0).getDate()
  return {
    blanks: (new Date(year, month - 1, 1).getDay() + 6) % 7,
    days: Array.from({ length: count }, (_, index) => `${monthKey({ year, month })}-${String(index + 1).padStart(2, "0")}`),
  }
}
