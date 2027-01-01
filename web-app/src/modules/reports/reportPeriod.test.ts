import assert from "node:assert/strict"
import { test } from "node:test"
import { customPeriod, niceMax, reportPeriod } from "./reportPeriod.ts"

const at = (year: number, month: number, startDay = 1) => ({ year, month, startDay })

test("tháng chia theo tuần, sáu tháng gần đây kết thúc ở tháng đang xem", () => {
  const period = reportPeriod("month", at(2027, 1))
  assert.deepEqual([period.from, period.to, period.label], ["2027-01-01", "2027-01-31", "Tháng 1/2027"])
  assert.deepEqual(period.parts, ["2027-01-01", "2027-01-08", "2027-01-15", "2027-01-22", "2027-01-29", "2027-02-01"])
  assert.deepEqual(period.trend, ["2026-08-01", "2026-09-01", "2026-10-01", "2026-11-01", "2026-12-01", "2027-01-01", "2027-02-01"])
})

test("tháng bắt đầu ngày 25 thì quý và năm cũng lệch theo", () => {
  assert.deepEqual([reportPeriod("month", at(2026, 12, 25)).from, reportPeriod("month", at(2026, 12, 25)).to], ["2026-12-25", "2027-01-24"])
  const quarter = reportPeriod("quarter", at(2026, 12, 25))
  assert.deepEqual([quarter.label, quarter.from, quarter.to], ["Quý 4/2026", "2026-10-25", "2027-01-24"])
  assert.deepEqual(quarter.parts, ["2026-10-25", "2026-11-25", "2026-12-25", "2027-01-25"])
  const year = reportPeriod("year", at(2026, 7))
  assert.deepEqual([year.from, year.to, year.parts.length, year.trend[0], year.trend.at(-1)], ["2026-01-01", "2026-12-31", 13, "2022-01-01", "2027-01-01"])
})

test("khoảng tự chọn chia theo ngày, tuần hoặc tháng tuỳ độ dài", () => {
  assert.deepEqual(customPeriod("2026-12-30", "2027-01-01").parts, ["2026-12-30", "2026-12-31", "2027-01-01", "2027-01-02"])
  assert.equal(customPeriod("2026-01-01", "2026-02-15").partUnit, "week")
  assert.deepEqual(customPeriod("2026-01-31", "2026-05-15").parts, ["2026-01-31", "2026-02-28", "2026-03-31", "2026-04-30", "2026-05-16"])
  const long = customPeriod("2010-01-01", "2026-12-31")
  assert.deepEqual([long.partUnit, long.parts.length, long.parts[1], long.parts.at(-1)], ["year", 18, "2011-01-01", "2027-01-01"])
})

test("đỉnh trục làm tròn lên", () => {
  assert.deepEqual([0, 7, 120_000, 2_000_001].map(niceMax), [1, 10, 200_000, 3_000_000])
})
