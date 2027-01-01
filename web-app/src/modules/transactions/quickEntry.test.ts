import assert from "node:assert/strict"
import { test } from "node:test"
import { parseQuickEntry } from "./quickEntry.ts"
import { dayKey } from "../../shared/utils/month.ts"

// Cùng bộ câu với `quick_entry_test.dart` bên app. Thứ Năm.
const now = new Date(2026, 11, 31, 14, 30)
const day = (text: string, at = now) => dayKey(parseQuickEntry(text, at).date)

test("đọc đúng các cách viết số tiền", () => {
  const cases: Record<string, number> = {
    "cà phê 35k": 35000, "cà phê 35 K": 35000, "cà phê 35": 35000, "cà phê 35.000": 35000, "cà phê 35.000đ": 35000,
    "ăn 35 nghìn": 35000, "ăn 35 ngàn": 35000, "tivi 1,250,000": 1250000, "tivi 12.500.000 đồng": 12500000,
    "học phí 1tr5": 1500000, "học phí 1tr250": 1250000, "học phí 1,5tr": 1500000, "học phí 1.5 triệu": 1500000,
    "học phí 2 triệu rưỡi": 2500000, "mua đất 1 tỷ 2": 1000000000, "mua đất 1,2 tỷ": 1200000000,
    "2 ly cà phê 70k": 70000, "50k xăng": 50000, "cà phê": 0, "": 0,
  }
  for (const [text, expected] of Object.entries(cases)) assert.equal(parseQuickEntry(text, now).amount, expected, text)
  assert.equal(parseQuickEntry("coffee 4.5", now, "USD").amount, 4.5)
  assert.equal(parseQuickEntry("hotel 120", now, "USD").amount, 120)
  assert.equal(parseQuickEntry("hotel 1,200 usd", now, "USD").amount, 1200)
})

test("đọc đúng ngày, mặc định là hôm nay", () => {
  const cases: Record<string, string> = {
    "ăn 45k": "2026-12-31", "ăn 45k hôm qua": "2026-12-30", "an 45k hom qua": "2026-12-30", "nhậu tối qua 300k": "2026-12-30",
    "ăn 45k hôm kia": "2026-12-29", "ăn 45k thứ 5": "2026-12-31", "ăn 45k thứ 6": "2026-12-25", "ăn 45k chủ nhật": "2026-12-27",
    "ăn 45k 15/12": "2026-12-15", "ăn 45k 1/6/2025": "2025-06-01", "mua quà 45k": "2026-12-31", "thu 2 triệu": "2026-12-31",
    "ăn 45k 31/2": "2026-12-31",
  }
  for (const [text, expected] of Object.entries(cases)) assert.equal(day(text), expected, text)
  assert.equal(day("ăn 45k hôm qua".normalize("NFD")), "2026-12-30")
  assert.equal(day("ăn 45k 28/12", new Date(2027, 0, 2)), "2026-12-28")
})

test("ghi chú là phần còn lại; câu vay nợ ra đúng chiều và tên người", () => {
  const note = (text: string) => parseQuickEntry(text, now).note
  assert.deepEqual(["cà phê 35k hôm qua", "hôm qua, ăn trưa - 45k", "2 ly cà phê 70k"].map(note), ["Cà phê", "Ăn trưa", "2 ly cà phê"])
  const debt = (text: string) => {
    const entry = parseQuickEntry(text, now)
    return [entry.debtCategory, entry.person]
  }
  assert.deepEqual(debt("cho Lan vay 500k"), ["Cho vay", "Lan"])
  assert.deepEqual(debt("cho anh nam mượn 1tr"), ["Cho vay", "Anh Nam"])
  assert.deepEqual(debt("cho vay Lan 500k"), ["Cho vay", "Lan"])
  assert.deepEqual(debt("trả nợ Minh 200k"), ["Trả nợ", "Minh"])
  assert.deepEqual(debt("Lan trả nợ 500k hôm qua"), ["Thu nợ", "Lan"])
  assert.deepEqual(debt("mượn Minh 2tr"), ["Đi vay", "Minh"])
  assert.deepEqual(debt("cà phê 35k"), [undefined, undefined])
})
