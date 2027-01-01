import assert from "node:assert/strict"
import { test } from "node:test"
import { categoryGuesser } from "./guessCategory.ts"

type Categories = Parameters<typeof categoryGuesser>[0]
const category = (name: string, isSystem: boolean) => ({ id: name, name, transactionType: 2, isSystem, isActive: true }) as unknown as Categories[number]

test("danh mục tự tạo trùng từ khoá của danh mục có sẵn thì danh mục tự tạo thắng", () => {
  const list = [category("Ăn uống", true), category("Cà phê", false)]
  for (const categories of [list, list.toReversed()]) {
    const guess = categoryGuesser(categories, [], "vi")
    assert.equal(guess("cà phê với khách")?.name, "Cà phê")
    assert.equal(guess("ăn trưa")?.name, "Ăn uống")
  }
})
