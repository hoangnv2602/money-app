import assert from "node:assert/strict"
import { readFileSync } from "node:fs"
import { test } from "node:test"
import { dayKey } from "../../shared/utils/month.ts"
import { categoryGuesser } from "./guessCategory.ts"
import { parseQuickEntry, walletFor } from "./quickEntry.ts"

type Row = [text: string, amount: number, day: string, note: string, category: string | null, person: string | null]
// App đọc cùng file này, nên hai bản phải ra cùng kết quả.
const languages: Record<string, { currency: string; cases: Row[] }> = JSON.parse(
  readFileSync(new URL("../../../../i18n/quick-entry/cases.json", import.meta.url), "utf8"),
)
const names: [string, number][] = [
  ["Ăn sáng", 2], ["Ăn uống", 2], ["Đi chợ", 2], ["Di chuyển", 2], ["Mua sắm", 2], ["Hoá đơn & Tiện ích", 2], ["Nhà cửa", 2], ["Sức khoẻ", 2],
  ["Giải trí", 2], ["Giáo dục", 2], ["Con cái", 2], ["Đầu tư", 2], ["Lương", 1], ["Thưởng", 1], ["Thu nhập khác", 1],
]
type Categories = Parameters<typeof categoryGuesser>[0]
const categories = names.map(([name, transactionType]) => ({ id: name, name, transactionType, isSystem: true, isActive: true })) as Categories

for (const [language, { currency, cases }] of Object.entries(languages)) {
  test(`ghi nhanh bằng ${language}`, () => {
    const guess = categoryGuesser(categories, [], language)
    const read = ([text]: Row) => {
      const entry = parseQuickEntry(text, new Date(2026, 11, 31, 14, 30), currency, false, language)
      return [text, entry.amount, dayKey(entry.date), entry.note, entry.debtCategory ?? guess(entry.note)?.name ?? null, entry.person ?? null]
    }
    assert.deepEqual(cases.map(read), cases)
  })
}

test("loại tiền người dùng gõ chọn đúng ví hoặc đem đi quy đổi", () => {
  type CurrencyRow = [language: string, wallets: string[], keep: boolean, home: string, text: string, amount: number, wallet: string, from: string | null]
  const { cases }: { cases: CurrencyRow[] } = JSON.parse(readFileSync(new URL("../../../../i18n/quick-entry/currency-cases.json", import.meta.url), "utf8"))
  const read = ([language, codes, keep, home, text]: CurrencyRow) => {
    const wallets = codes.map((currency, index) => ({ currency, isDefault: index === 0 }))
    const entry = parseQuickEntry(text, new Date(2026, 11, 31, 14, 30), codes[0], false, language)
    const { wallet, from } = walletFor(entry.currencies, wallets[0], wallets, keep, home)
    return [language, codes, keep, home, text, entry.amount, wallet.currency, from ?? null]
  }
  assert.deepEqual(cases.map(read), cases)
})
