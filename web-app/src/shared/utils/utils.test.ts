import assert from "node:assert/strict"
import { test } from "node:test"
import { displayAmountInput, formatMoney, formatSigned, parseAmountInput, parsePastedAmount } from "./money.ts"
import { monthKey, monthRange, parseMonth, shiftMonth, withDay } from "./month.ts"
import { periodLabel, periodRange, PeriodType, shiftPeriod } from "./period.ts"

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
  assert.equal(monthKey(shiftMonth({ year: 2026, month: 12 }, 1)), "2027-01")
  assert.equal(monthKey(parseMonth("2026-13", new Date(2026, 4, 1))), "2026-05")
  const { startDate, endDate } = monthRange({ year: 2026, month: 12 })
  assert.deepEqual(new Date(startDate), new Date(2026, 11, 1))
  assert.deepEqual(new Date(endDate), new Date(2026, 11, 31, 23, 59, 59))
  assert.deepEqual(withDay("2026-02-03", new Date(2026, 0, 31, 9, 8, 7)), new Date(2026, 1, 3, 9, 8, 7))
})

test("kỳ ngân sách chia giống server", () => {
  assert.deepEqual(periodRange(PeriodType.Week, "2026-12-31"), { start: "2026-12-28", end: "2027-01-03" })
  // Chủ nhật thuộc tuần bắt đầu từ thứ Hai trước đó.
  assert.deepEqual(periodRange(PeriodType.Week, "2027-01-03"), { start: "2026-12-28", end: "2027-01-03" })
  assert.deepEqual(periodRange(PeriodType.Month, "2028-02-29"), { start: "2028-02-01", end: "2028-02-29" })
  assert.deepEqual(periodRange(PeriodType.Quarter, "2026-12-31"), { start: "2026-10-01", end: "2026-12-31" })
  assert.deepEqual(periodRange(PeriodType.Year, "2026-05-05"), { start: "2026-01-01", end: "2026-12-31" })
  assert.equal(shiftPeriod(PeriodType.Month, "2026-12-31", 1), "2027-01-01")
  assert.equal(shiftPeriod(PeriodType.Quarter, "2026-01-15", -1), "2025-10-01")
  assert.equal(periodLabel(PeriodType.Quarter, "2026-12-31"), "Quý 4/2026")
  assert.equal(periodLabel(PeriodType.Week, "2026-12-31"), "28/12 - 03/01/2027")
})
