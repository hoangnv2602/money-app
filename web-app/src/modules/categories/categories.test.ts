import assert from "node:assert/strict"
import { test } from "node:test"
import type { Category } from "./categories.api"
import { categoryOptions } from "./categoryOptions.ts"
import { toggleHidden } from "./toggleHidden.ts"

const category = (id: string, parentCategoryId?: string) => ({ id, name: id, parentCategoryId }) as Category
const all = [category("An"), category("An-Cho", "An"), category("An-Sang", "An"), category("Choi"), category("Nha")]
const ids = (usage?: Record<string, number>) => categoryOptions(all, usage).map((option) => option.id)

test("xếp theo tên, hoặc hay dùng trước với lượt của con tính cho cha", () => {
  assert.deepEqual(ids(), ["An", "An-Cho", "An-Sang", "Choi", "Nha"])
  assert.deepEqual(ids({ Choi: 3, "An-Sang": 4 }), ["An", "An-Sang", "An-Cho", "Choi", "Nha"])
  assert.deepEqual(ids({ Choi: 5, "An-Sang": 4 }), ["Choi", "An", "An-Sang", "An-Cho", "Nha"])
})

test("bật con thì bật cả cha, tắt cha thì tắt cả con", () => {
  assert.deepEqual(toggleHidden([], all, all[0], false), ["An", "An-Cho", "An-Sang"])
  assert.deepEqual(toggleHidden(["An", "An-Cho", "An-Sang"], all, all[1], true), ["An-Sang"])
  assert.deepEqual(toggleHidden(["Choi"], all, all[2], false), ["Choi", "An-Sang"])
})
