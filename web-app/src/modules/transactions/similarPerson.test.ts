import assert from "node:assert/strict"
import { readFileSync } from "node:fs"
import { test } from "node:test"
import { similarPerson } from "./similarPerson.ts"

test("gợi ý người đã có trong sổ nợ khi tên chỉ lệch đuôi hoặc thiếu dấu", () => {
  type Row = [language: string, typed: string, names: string[], expected: string | null]
  // App đọc cùng file này, nên hai bản phải ra cùng kết quả.
  const { cases }: { cases: Row[] } = JSON.parse(readFileSync(new URL("../../../../i18n/quick-entry/person-cases.json", import.meta.url), "utf8"))
  assert.deepEqual(cases.map(([language, typed, names]) => [language, typed, names, similarPerson(typed, names, language)]), cases)
})
