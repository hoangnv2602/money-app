import assert from "node:assert/strict"
import { test } from "node:test"
import { displayAmountInput, formatMoney, formatSigned, parseAmountInput, parsePastedAmount } from "./money.ts"
import { monthKey, monthRange, parseMonth, shiftMonth, withDay } from "./month.ts"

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
