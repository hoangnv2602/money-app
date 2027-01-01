import assert from "node:assert/strict"
import { test } from "node:test"
import { guessCurrency, mainCurrency } from "./currency.ts"
import { displayAmountInput, formatCompact, formatMoney, formatSigned, parseAmountInput, parsePastedAmount } from "./money.ts"
import { currentMonth, dayEnd, dayInMonth, dayStart, formatDay, monthDays, monthKey, monthRange, monthSpan, parseMonth, shiftMonth, withDay } from "./month.ts"
import { periodLabel, periodRange, PeriodType, shiftPeriod } from "./period.ts"

// Các câu thử về ngày dùng giờ máy; cố định để máy nào chạy cũng ra một kết quả.
process.env.TZ = "Asia/Ho_Chi_Minh"

test("tiền ghi đúng đơn vị, không gắn đ cho ngoại tệ", () => {
  assert.equal(formatMoney(1234567, "VND"), "1.234.567 đ")
  assert.equal(formatMoney(65.5, "USD"), "65,5 USD")
  assert.equal(formatSigned(500, "VND", false), "-500 đ")
  assert.equal(formatSigned(500, "VND", true), "+500 đ")
  assert.equal(formatSigned(0, "VND", true), "0 đ")
})

test("ô số tiền: gõ phím chấm với tiền đồng là ngăn hàng nghìn, với đô la là phần lẻ", () => {
  assert.equal(parseAmountInput("35.", "VND", true), "35")
  assert.equal(parseAmountInput("35.000", "VND"), "35000")
  assert.equal(parseAmountInput("12.", "USD", true), "12.")
  assert.equal(parseAmountInput("1.250.", "USD", true), "1250.")
  assert.equal(parseAmountInput("12,505", "USD"), "12.50")
  // Xoá lùi từ "1.250" còn "1.25": vẫn là một trăm hai lăm.
  assert.equal(parseAmountInput("1.25", "USD"), "125")
  assert.equal(parseAmountInput("007", "VND"), "7")
  assert.equal(parseAmountInput("abc", "VND"), "")
})

test("dán số từ nơi khác", () => {
  assert.equal(parsePastedAmount("12.50"), "12.50")
  assert.equal(parsePastedAmount("1.250.000 đ"), "1250000")
  assert.equal(parsePastedAmount("1,250.75"), "1250.75")
  assert.equal(parsePastedAmount("1.250,75"), "1250.75")
})

test("hiện lại chuỗi thô có ngăn hàng nghìn", () => {
  assert.equal(displayAmountInput("1234567.5"), "1.234.567,5")
  assert.equal(displayAmountInput("12."), "12,")
  assert.equal(displayAmountInput(""), "")
})

test("tháng", () => {
  assert.equal(monthKey(shiftMonth({ year: 2026, month: 12, startDay: 1 }, 1)), "2027-01")
  assert.equal(monthKey(parseMonth("2026-13", 1, new Date(2026, 4, 1))), "2026-05")
  const { startDate, endDate } = monthRange({ year: 2026, month: 12, startDay: 1 })
  assert.deepEqual(new Date(startDate), new Date(2026, 11, 1))
  assert.deepEqual(new Date(endDate), new Date(2026, 11, 31, 23, 59, 59))
  assert.deepEqual(withDay("2026-02-03", new Date(2026, 0, 31, 9, 8, 7)), new Date(2026, 1, 3, 9, 8, 7))
})

test("kỳ ngân sách chia giống server", () => {
  assert.deepEqual(periodRange(PeriodType.Week, "2026-12-31", 1), { start: "2026-12-28", end: "2027-01-03" })
  // Chủ nhật thuộc tuần bắt đầu từ thứ Hai trước đó.
  assert.deepEqual(periodRange(PeriodType.Week, "2027-01-03", 1), { start: "2026-12-28", end: "2027-01-03" })
  assert.deepEqual(periodRange(PeriodType.Month, "2028-02-29", 1), { start: "2028-02-01", end: "2028-02-29" })
  assert.deepEqual(periodRange(PeriodType.Quarter, "2026-12-31", 1), { start: "2026-10-01", end: "2026-12-31" })
  assert.deepEqual(periodRange(PeriodType.Year, "2026-05-05", 1), { start: "2026-01-01", end: "2026-12-31" })
  assert.equal(shiftPeriod(PeriodType.Month, "2026-12-31", 1, 1), "2027-01-01")
  assert.equal(shiftPeriod(PeriodType.Quarter, "2026-01-15", -1, 1), "2025-10-01")
  assert.equal(periodLabel(PeriodType.Quarter, "2026-12-31", 1), "Quý 4/2026")
  assert.equal(periodLabel(PeriodType.Week, "2026-12-31", 1), "28/12 - 03/01/2027")
})

test("ô lịch viết tắt số tiền", () => {
  assert.equal(formatCompact(1250000), "+1,3tr")
  assert.equal(formatCompact(-290000), "-290k")
  assert.equal(formatCompact(2e9), "+2tỷ")
  assert.equal(formatCompact(-40.5), "-40,5")
  assert.equal(formatCompact(0), "0")
})

test("lịch tháng bắt đầu từ thứ Hai, ngày cắt theo giờ Việt Nam", () => {
  const { blanks, days } = monthDays({ year: 2026, month: 11 })
  assert.equal(blanks, 6)
  assert.deepEqual([days.length, days[0], days[29]], [30, "2026-11-01", "2026-11-30"])
  assert.equal(monthDays({ year: 2028, month: 2 }).days.length, 29)
  assert.equal(formatDay("2026-12-31"), "31/12/2026")
  assert.equal(dayStart("2026-12-31"), "2026-12-30T17:00:00.000Z")
  assert.equal(dayEnd("2026-12-31"), "2026-12-31T16:59:59.999Z")
})

test("tháng bắt đầu từ ngày khác ngày 1 gọi tên theo ngày đầu", () => {
  assert.equal(monthKey(currentMonth(25, new Date(2027, 0, 1))), "2026-12")
  assert.equal(monthKey(currentMonth(25, new Date(2026, 11, 25))), "2026-12")
  assert.equal(monthKey(currentMonth(1, new Date(2027, 0, 1))), "2027-01")

  const month = { year: 2026, month: 12, startDay: 25 }
  assert.equal(monthSpan(month), "25/12 - 24/1")
  assert.equal(monthSpan({ ...month, startDay: 1 }), null)
  const { startDate, endDate } = monthRange(month)
  assert.equal(new Date(startDate).getTime(), new Date(2026, 11, 25).getTime())
  assert.equal(new Date(endDate).getTime(), new Date(2027, 0, 24, 23, 59, 59).getTime())

  assert.equal(dayInMonth(month, new Date(2027, 0, 1)), "2027-01-01")
  assert.equal(dayInMonth(month, new Date(2027, 5, 1)), "2027-01-08")
  assert.equal(dayInMonth({ ...month, startDay: 1 }, new Date(2027, 5, 1)), "2026-12-15")

  assert.deepEqual(periodRange(PeriodType.Month, "2027-01-01", 25), { start: "2026-12-25", end: "2027-01-24" })
  assert.equal(shiftPeriod(PeriodType.Month, "2027-01-01", 1, 25), "2027-01-25")
  assert.equal(periodLabel(PeriodType.Month, "2027-01-01", 25), "Tháng 12/2026 (25/12 - 24/01/2027)")
  assert.equal(periodLabel(PeriodType.Year, "2027-01-01", 25), "Năm 2027")
})

test("đoán loại tiền theo nước của trình duyệt", () => {
  const guesses = ["vi", "vi-VN", "en", "en-US", "de-DE", "ja-JP", "es-PE", "ru", "zh-Hant-TW"].map((language) => guessCurrency(language))
  assert.deepEqual(guesses, ["VND", "VND", "USD", "USD", "EUR", "JPY", "PEN", "RUB", "TWD"])
})

test("loại tiền chính: ví mặc định trước, không có thì ví lâu nhất", () => {
  const usd = { currency: "USD", isDefault: false, createdAt: "2026-01-01T00:00:00Z" }
  const eur = { currency: "EUR", isDefault: false, createdAt: "2026-05-01T00:00:00Z" }
  assert.equal(mainCurrency([eur, usd]), "USD")
  assert.equal(mainCurrency([usd, { ...eur, isDefault: true }]), "EUR")
})
