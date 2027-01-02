import assert from "node:assert/strict"
import { test } from "node:test"
import { categoryLook, guessIcon, iconColor } from "./categoryLook.ts"

test("đoán icon theo tên, cụm hẹp nghĩa thắng", () => {
  const cases = { "Cà phê": "coffee", "Hoá đơn điện": "bolt", "Hoá đơn điện thoại": "phone_call", "Bảo hiểm xe máy": "insurance", "Gửi tiết kiệm": "savings", Groceries: "shopping_cart" }
  for (const [name, icon] of Object.entries(cases)) assert.equal(guessIcon(name), icon, name)
  assert.equal(guessIcon("Zxq"), null)
})

test("icon đã chọn thì giữ nguyên, màu theo icon", () => {
  assert.deepEqual(categoryLook("Cà phê", "star", "#000000"), { icon: "star", color: iconColor("star") })
  assert.deepEqual(categoryLook("Zxq", "category", "#123456"), { icon: "category", color: "#123456" })
})
