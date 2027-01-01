import assert from "node:assert/strict"
import { readdirSync, readFileSync } from "node:fs"
import { test } from "node:test"

// Mỗi file test chạy một tiến trình riêng, nên giả làm trình duyệt Mỹ ở đây không ảnh hưởng file khác.
Object.assign(globalThis, { document: { cookie: "" } })
Object.defineProperty(globalThis, "navigator", { value: { language: "en-US" } })

const { pickLanguage, plural, t } = await import("./i18n.ts")
const money = await import("../utils/money.ts")
const month = await import("../utils/month.ts")
const { periodLabel, PeriodType } = await import("../utils/period.ts")
const { systemName } = await import("../utils/systemNames.ts")
const { exportRows } = await import("../../modules/data-files/exportRows.ts")
const { writeCsv } = await import("../../modules/data-files/csv.ts")
const { detectTable } = await import("../../modules/data-files/importTable.ts")
const { parseRows } = await import("../../modules/data-files/importRows.ts")

test("chọn ngôn ngữ: đã lưu, rồi tới trình duyệt", () => {
  assert.equal(pickLanguage("vi", "en-US"), "vi")
  assert.equal(pickLanguage(undefined, "vi-VN,vi;q=0.9,en;q=0.8"), "vi")
  assert.equal(pickLanguage(undefined, "fr-FR,fr;q=0.9"), "en")
  assert.equal(pickLanguage("xx", "en"), "en")
})

test("số tiền kiểu tiếng Anh: gõ gì hiện nấy", () => {
  assert.equal(t("vi", "en"), "en")
  assert.equal(money.formatMoney(1234.5, "USD"), "1,234.5 USD")
  assert.equal(money.parseAmountInput("1,234.5", "USD", true), "1234.5")
  assert.equal(money.parseAmountInput("1,234", "VND"), "1234")
  assert.equal(money.displayAmountInput("1234.5"), "1,234.5")
  assert.equal(money.formatCompact(-1_200_000), "-1.2M")
})

test("ngày kiểu Mỹ", () => {
  assert.equal(month.formatDay("2026-12-31"), "12/31/2026")
  assert.equal(month.monthLabel({ year: 2026, month: 12 }), "Dec 2026")
  assert.equal(month.monthSpan({ year: 2026, month: 12, startDay: 25 }), "12/25 - 1/24")
  assert.equal(periodLabel(PeriodType.Quarter, "2026-05-03", 1), "Q2 2026")
  assert.equal(plural(1, "day"), "1 day")
  assert.equal(plural(1200, "day"), "1,200 days")
  assert.equal(systemName("Ăn uống"), "Food & drinks")
})

test("file xuất bằng tiếng Anh nhập lại được", () => {
  const tx = { transactionDate: "2026-12-05T05:00:00Z", walletId: "w", walletName: "Cash", amount: 4.5 }
  const table = exportRows(
    [
      { ...tx, transactionType: 2, categoryName: "Ăn uống", note: "Coffee" },
      { ...tx, transactionType: 6, counterparty: "Ann", categoryName: "Cho vay" },
      { ...tx, transactionType: 4, isTransfer: true },
    ] as unknown as Parameters<typeof exportRows>[0],
    () => "USD",
  )
  const { rows, issues } = parseRows(detectTable(table), new Date(2026, 11, 31))
  assert.deepEqual(issues, [])
  assert.deepEqual(
    rows.map((row) => [row.kind, row.isOutgoing, row.amount, row.category, row.wallet, row.currency, row.person]),
    [
      ["normal", true, 4.5, "Food & drinks", "Cash", "USD", ""],
      ["debt", true, 4.5, "Lent", "Cash", "USD", "Ann"],
      ["transfer", true, 4.5, "", "Cash", "USD", ""],
    ],
  )
})

test("ngày trong CSV tiếng Anh ghi năm trước", () => {
  assert.match(writeCsv([[new Date(2026, 3, 3)]]), /2026-04-03/)
})

test("chữ hiện ra phải có cả hai thứ tiếng", () => {
  const letter = /[ăâđêôơưàảãáạằẳẵắặầẩẫấậèẻẽéẹềểễếệìỉĩíịòỏõóọồổỗốộờởỡớợùủũúụừửữứựỳỷỹýỵ]/i
  const src = new URL("../../", import.meta.url)
  // Chữ giữa hai thẻ, hoặc thuộc tính chỉ để hiện. Câu đặt trong hàm thì không bắt được hết.
  const hardcoded = />[^<>{}`"]*[<{]|(?:title|label|hint|placeholder|aria-label)="[^"]*"/g
  const missing = readdirSync(src, { recursive: true, encoding: "utf8" })
    .filter((file) => file.endsWith(".tsx"))
    .flatMap((file) =>
      (readFileSync(new URL(file, src), "utf8").replace(/\/\/.*|\/\*[\s\S]*?\*\//g, "").match(hardcoded) ?? [])
        .filter((text) => letter.test(text) && !text.includes("Tiếng Việt") && !/=>/.test(text))
        .map((text) => `${file}: ${text.trim()}`),
    )
  assert.deepEqual(missing, [])
})
