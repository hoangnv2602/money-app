/** Tháng đang xem, viết trên địa chỉ trang dạng "2026-12". `month` từ 1 tới 12. */
export interface Month {
  year: number
  month: number
}

export function currentMonth(now = new Date()): Month {
  return { year: now.getFullYear(), month: now.getMonth() + 1 }
}

export function parseMonth(text: string | null, now = new Date()): Month {
  const match = /^(\d{4})-(0[1-9]|1[0-2])$/.exec(text ?? "")
  return match ? { year: Number(match[1]), month: Number(match[2]) } : currentMonth(now)
}

export const monthKey = ({ year, month }: Month) => `${year}-${String(month).padStart(2, "0")}`

export function shiftMonth({ year, month }: Month, by: number): Month {
  const date = new Date(year, month - 1 + by, 1)
  return { year: date.getFullYear(), month: date.getMonth() + 1 }
}

/** Đầu tháng tới giây cuối tháng theo giờ của máy, gửi đi bằng UTC. */
export function monthRange({ year, month }: Month) {
  return {
    startDate: new Date(year, month - 1, 1).toISOString(),
    endDate: new Date(year, month, 1, 0, 0, -1).toISOString(),
  }
}

/** Ngày theo giờ của máy, dạng ô chọn ngày của trình duyệt cần: "2026-12-31". */
export const dayKey = (date: Date) => `${monthKey(currentMonth(date))}-${String(date.getDate()).padStart(2, "0")}`

/** Ghép ngày vừa chọn với giờ sẵn có, để sửa ngày không làm mất giờ ghi ban đầu. */
export function withDay(day: string, time: Date): Date {
  const [year, month, date] = day.split("-").map(Number)
  return new Date(year, month - 1, date, time.getHours(), time.getMinutes(), time.getSeconds())
}
