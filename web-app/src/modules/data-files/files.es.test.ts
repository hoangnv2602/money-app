import assert from "node:assert/strict"
import { readFileSync } from "node:fs"
import { test } from "node:test"
import type { Category } from "@/modules/categories"
import type { Transaction } from "@/modules/transactions"
import type { Wallet } from "@/modules/wallets"

// Giả làm trình duyệt Tây Ban Nha, trước khi nạp các module đọc ngôn ngữ.
Object.assign(globalThis, {
  document: { documentElement: { lang: "es" } },
  __messages: JSON.parse(readFileSync(new URL("../../messages/es.json", import.meta.url), "utf8")),
})
Object.defineProperty(globalThis, "navigator", { value: { language: "es-ES" } })

const { writeCsv } = await import("./csv.ts")
const { exportRows } = await import("./exportRows.ts")
const { buildPlan } = await import("./importPlan.ts")
const { parseRows } = await import("./importRows.ts")
const { detectTable, isReady } = await import("./importTable.ts")
const { readTable } = await import("./readTable.ts")

test("file xuất bằng tiếng Tây Ban Nha thì nhập lại không sinh thêm gì", async () => {
  const now = new Date(2026, 11, 31, 9)
  const wallet = { id: "w1", name: "Efectivo", balance: 0, currency: "EUR", isDefault: true } as Wallet
  const categories = [{ id: "c1", name: "Ăn uống", transactionType: 2, isSystem: true, isActive: true } as Category]
  const history = [
    { walletId: "w1", walletName: "Efectivo", amount: 12.5, transactionType: 2, transactionDate: new Date(2026, 4, 3, 10).toISOString(), categoryName: "Ăn uống", note: "Café" },
  ] as Transaction[]

  const rows = exportRows(history, () => "EUR")
  assert.ok(rows.flat().includes("Comida y bebida"), rows.flat().join("|"))
  const table = detectTable(await readTable(new TextEncoder().encode(writeCsv(rows))))
  assert.ok(isReady(table))
  const plan = (past: Transaction[]) => buildPlan({ ...parseRows(table, now), wallets: [wallet], categories, history: past, now })
  const again = plan(history)
  assert.deepEqual([again.transactions.length, again.duplicates, again.issues.length], [0, 1, 0])
  assert.deepEqual(plan([]).transactions.map((item) => [item.category?.id, item.type]), [["c1", 2]])
})
