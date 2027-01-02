import assert from "node:assert/strict"
import { readFileSync } from "node:fs"
import { test } from "node:test"
import { ENGLISH_NAMES } from "../../shared/utils/systemNames.ts"
import { artOf } from "./categoryLook.ts"

const source = readFileSync(new URL("../../../../api/src/DDD.EntityFrameworkCore/Seeders/CategorySeeder.cs", import.meta.url), "utf8")
const categories = [...source.matchAll(/new\(new\("(.+?)"\), "(.+?)", "(\w+)", "#\w+", (\w+)GroupId, TransactionType\.(\w+), \d+(?:, "(.+?)")?\)/g)].map(
  ([, id, name, icon, group, type, parent]) => ({ id, name, icon, group, type, parent }),
)

test("danh mục dùng chung: không trùng hình, không trùng tên, có hình và có bản dịch", () => {
  assert.equal(categories.length, 81)
  for (const field of ["id", "name", "icon"] as const) assert.equal(new Set(categories.map((c) => c[field])).size, categories.length, field)
  for (const { name, icon } of categories) {
    assert.ok(artOf(icon), icon)
    assert.ok(ENGLISH_NAMES[name], name)
  }
})

test("danh mục con đứng sau cha, cùng nhóm, cùng loại, chỉ hai cấp", () => {
  for (const [index, child] of categories.entries()) {
    if (!child.parent) continue
    const parent = categories.slice(0, index).find((c) => c.name === child.parent)
    assert.ok(parent && !parent.parent, child.name)
    assert.deepEqual([child.group, child.type], [parent.group, parent.type], child.name)
  }
})
