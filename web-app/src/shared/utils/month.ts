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

/** "2026-12-31" thành "31/12/2026". */
export const formatDay = (day: string) => day.split("-").reverse().join("/")

// Lịch do server gom theo ngày ở Việt Nam, nên danh sách của một ngày cũng phải cắt theo giờ đó.
export const dayStart = (day: string) => new Date(`${day}T00:00:00+07:00`).toISOString()
export const dayEnd = (day: string) => new Date(`${day}T23:59:59.999+07:00`).toISOString()

/** Các ngày trong tháng và số ô trống trước ngày 1, tuần bắt đầu từ thứ Hai. */
export function monthDays({ year, month }: Month) {
  const count = new Date(year, month, 0).getDate()
  return {
    blanks: (new Date(year, month - 1, 1).getDay() + 6) % 7,
    days: Array.from({ length: count }, (_, index) => `${monthKey({ year, month })}-${String(index + 1).padStart(2, "0")}`),
  }
}
