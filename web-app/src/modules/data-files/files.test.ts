import assert from "node:assert/strict"
import { readFile } from "node:fs/promises"
import { test } from "node:test"
import type { Category } from "@/modules/categories"
import type { Transaction } from "@/modules/transactions"
import type { Wallet } from "@/modules/wallets"
import { FileError } from "./cell.ts"
import { writeCsv } from "./csv.ts"
import { exportRows, matchesType } from "./exportRows.ts"
import { similarPeople } from "./importPeople.ts"
import { buildPlan } from "./importPlan.ts"
import { parseAmount, parseRows } from "./importRows.ts"
import { detectTable, isReady, withColumn } from "./importTable.ts"
import { readTable } from "./readTable.ts"
import { writeXlsx } from "./xlsx.ts"
import { parentForImport } from "./importCategoryParent.ts"

const NOW = new Date(2026, 11, 31, 9)

const cash = { id: "w1", name: "Tiền mặt", balance: 500000, currency: "VND", isDefault: true } as Wallet
const usd = { id: "w2", name: "Ví USD", balance: 0, currency: "USD" } as Wallet
const category = (name: string, transactionType: number) => ({ id: name, name, transactionType, isSystem: true, isActive: true }) as Category
const categories = [
  category("Ăn uống", 2), category("Lương", 1), category("Thu nhập khác", 1), category("Đi vay", 3), category("Thu nợ", 3), category("Cho vay", 6),
]

const bytes = (text: string) => new TextEncoder().encode(text)
const parse = async (file: string | Uint8Array) => parseRows(detectTable(await readTable(typeof file === "string" ? bytes(file) : file)), NOW)
const plan = async (file: string | Uint8Array, history: Transaction[] = [], more = {}) =>
  buildPlan({ ...(await parse(file)), wallets: [cash, usd], categories, history, now: NOW, ...more })

const tx = (transactionType: number, amount: number, day: number, more: Partial<Transaction> = {}) =>
  ({
    walletId: "w1",
    walletName: more.walletId === "w2" ? "Ví USD" : "Tiền mặt",
    amount,
    transactionType,
    transactionDate: new Date(2026, 4, day, 20).toISOString(),
    isTransfer: transactionType === 4 || transactionType === 5,
    categoryId: more.categoryName,
    ...more,
  }) as Transaction

test("đọc đúng các cách viết số tiền", () => {
  const cases: [string | number, number | null][] = [
    ["35.000", 35000], ["35,000", 35000], ["1.250.000 đ", 1250000], ["-1,250,000", -1250000], ["(50.000)", -50000],
    ["1.234,56", 1234.56], ["$1,234.56", 1234.56], ["12,5", 12.5], ["12.50", 12.5], ["0.125", 0.13], ["+150000", 150000],
    ["1.234", 1234], [1.234, 1.234], ["abc", null], ["", null], ["12a", null],
  ]
  for (const [text, expected] of cases) assert.equal(parseAmount(text), expected, String(text))
})

test("đọc ngày, nhìn cả cột để biết tháng hay ngày đứng trước", async () => {
  const dates = async (...cells: string[]) => (await parse(`Ngày;Số tiền\n${cells.map((cell) => `${cell};1000`).join("\n")}`)).rows.map((row) => row.date)

  assert.deepEqual(await dates("03/04/2026"), [new Date(2026, 3, 3, 12)])
  assert.deepEqual(await dates("03/04/2026", "12/25/2026"), [new Date(2026, 2, 4, 12), new Date(2026, 11, 25, 12)])
  assert.deepEqual(await dates("2026-04-03 18:05:00", "3-4-26", "Thứ Sáu, 03/04/2026 6:05 PM"), [
    new Date(2026, 3, 3, 18, 5), new Date(2026, 3, 3, 12), new Date(2026, 3, 3, 18, 5),
  ])
  // Nhập buổi sáng: khoản của hôm nay không được thành giao dịch tương lai.
  assert.deepEqual(await dates("31/12/2026"), [NOW])
  assert.match((await parse("Ngày;Số tiền\n31/02/2026;1000")).issues[0].reason, /ngày/)
})

test("CSV: dấu ngăn cột, ô có xuống dòng, BOM, UTF-16, file không đọc được", async () => {
  const [row] = (await parse('\uFEFFDate,Amount,Note\r\n2026-01-02,"-1,500","Ăn ""ngon""\nvới bạn"\r\n')).rows
  assert.equal(row.amount, 1500)
  assert.equal(row.note, 'Ăn "ngon"\nvới bạn')
  assert.deepEqual((await parse("Ngày;Số tiền\n01/02/2026;12,5\n02/02/2026;7,25")).rows.map((r) => r.amount), [12.5, 7.25])

  const utf16 = new Uint8Array([0xff, 0xfe, ...[..."Ngày\tChi\n1/2/2026\t5"].flatMap((c) => [c.charCodeAt(0) & 255, c.charCodeAt(0) >> 8])])
  assert.deepEqual((await readTable(utf16))[0], ["Ngày", "Chi"])

  for (const bad of [[0x4e, 0x67, 0xe0, 0x79, 0x2c], [0xd0, 0xcf, 0x11, 0xe0], [0x50, 0x4b, 1, 2], []]) {
    await assert.rejects(readTable(new Uint8Array(bad)), FileError)
  }
})

test("chiều tiền: theo nhãn, theo dấu, không có gì thì theo danh mục", async () => {
  const types = async (csv: string) => (await plan(csv)).transactions.map((t) => t.type)
  assert.deepEqual(await types("Ngày;Loại;Số tiền\n1/2/2026;Thu nhập;5\n1/2/2026;Chi tiêu;5"), [1, 2])
  assert.deepEqual(await types("Ngày;Số tiền\n1/2/2026;5\n1/2/2026;-5"), [1, 2])
  assert.deepEqual(await types("Ngày;Số tiền;Danh mục\n1/2/2026;5;Lương\n1/2/2026;5;an uong\n1/2/2026;5;Lạ"), [1, 2, 2])
})

test("file Money Lover: nhận cột loại tiền, chuyển giữa hai ví không thành thu chi", async () => {
  const lines = [
    "Id\tNgày\tNhóm\tSố tiền\tĐơn vị tiền tệ\tGhi chú\tVí",
    "1\t01/02/2026\tChi sang sổ...\t-5000.00\tVND\t\tTiền mặt",
    "2\t01/02/2026\tThu từ sổ...\t5000.00\tVND\t\tTiền mặt",
    "3\t02/02/2026\tĂn uống\t-7.50\tUSD\tphở\tVí USD",
    "4\t02/02/2026\tĂn uống\t-9.00\tUSD\t\tTiền mặt",
  ]
  const result = await plan(lines.join("\n"))
  assert.deepEqual(result.transactions.map((t) => [t.row.kind, t.type]), [["transfer", 8], ["transfer", 7], ["normal", 2]])
  assert.deepEqual(result.categoryGroups, [])
  assert.deepEqual(result.issues.map((issue) => issue.line), [5])
})

test("không trộn USD vào ví VND, khoản tương lai chưa đổi số dư", async () => {
  const mixed = await plan("Ngày;Số tiền;Ví;Đơn vị tiền\n1/2/2026;5000;tien mat;đ\n1/2/2026;5;Ví USD;USD\n1/2/2026;7;Ví lạ;USD\n1/2/2026;8000;Ví khác;VND")
  assert.deepEqual(mixed.transactions.map((t) => t.walletId), ["w1", "w2", "w1"])
  assert.deepEqual(mixed.issues.map((issue) => issue.line), [4])
  assert.deepEqual([...mixed.balanceChanges], [["w1", -13000], ["w2", -5]])

  const future = await plan("Ngày;Số tiền;Ví\n1/2/2026;-5000;tien mat\n1/2/2099;-8000;tien mat")
  assert.equal(future.transactions.length, 2)
  assert.deepEqual([...future.balanceChanges], [["w1", -5000]])
})

test("đoán danh mục theo ghi chú, và theo lựa chọn của người dùng", async () => {
  const csv = "Ngày;Số tiền;Ghi chú;Danh mục\n1/2/2026;-5;Trà sữa với Lan;\n1/2/2026;-6;gì đó;\n1/2/2026;-7;x;Nuôi mèo"
  const first = await plan(csv)
  assert.deepEqual(first.transactions.map((t) => t.category?.name ?? t.newCategoryKey), ["Ăn uống", "-", "-nuoi meo"])
  const chosen = await plan(csv, [], { categoryChoices: { "-nuoi meo": categories[0] } })
  assert.equal(chosen.transactions[2].category?.name, "Ăn uống")
})

for (const format of ["csv", "xlsx"] as const) {
  test(`file ${format} tự xuất thì nhập lại không sinh thêm gì, thiếu thì bù đúng phần thiếu`, async () => {
    const coffee = { categoryName: "Ăn uống", note: "Cà phê, <bánh> & \"kem\"" }
    const history = [
      tx(2, 35000, 1, coffee),
      tx(2, 35000, 1, coffee),
      tx(1, 12.5, 2, { walletId: "w2", categoryName: "Lương" }),
      tx(4, 100000, 3),
      tx(6, 70000, 4, { categoryName: "Cho vay", counterparty: "Lan", dueDate: "2026-06-01T00:00:00Z" }),
      tx(3, 20000, 5, { categoryName: "Thu nợ", counterparty: "Lan" }),
      tx(8, 9000, 6),
    ]
    const rows = exportRows(history, (id) => (id === "w2" ? "USD" : "VND"))
    const file = format === "csv" ? bytes(writeCsv(rows)) : await writeXlsx(rows, "Giao dịch")

    const again = await plan(file, history)
    assert.deepEqual([again.transactions.length, again.duplicates, again.issues.length], [0, 7, 0])
    assert.equal((await plan(file, history.slice(1))).transactions[0].row.note, coffee.note)

    const fresh = await plan(file)
    assert.deepEqual([fresh.issues, fresh.categoryGroups], [[], []])
    assert.deepEqual([...fresh.balanceChanges], [["w1", -229000], ["w2", 12.5]])
    const byDay = new Map(fresh.transactions.map((t) => [t.row.date.getDate(), t]))
    assert.equal(byDay.get(3)?.type, 8, "chuyển ví không phải chi")
    assert.deepEqual([byDay.get(4)?.type, byDay.get(4)?.row.person, byDay.get(4)?.row.dueDate?.getMonth()], [6, "Lan", 5])
    assert.deepEqual([byDay.get(5)?.type, byDay.get(5)?.category?.name], [3, "Thu nợ"])
    assert.equal(history.filter((t) => matchesType(t, "debt")).length, 2)
  })
}

test("Excel: bỏ trang trống và dòng tiêu đề báo cáo, đọc ô ngày, bỏ dòng tổng", async () => {
  const { rows, issues } = await parse(await readFile(new URL("../../../../money_app/test/fixtures/import_sample.xlsx", import.meta.url)))
  assert.deepEqual(rows.map((r) => [r.date, r.amount, r.isOutgoing, r.category]), [
    [new Date(2026, 2, 4, 12), 35000, true, "Ăn uống"],
    [new Date(2026, 2, 5, 18, 30), 15000000, false, "Lương"],
    [new Date(2026, 2, 6, 12), 1250000, true, "Nuôi mèo"],
  ])
  assert.match(issues[0].reason, /số tiền/)
  assert.equal(issues[0].line, 7, "đúng số dòng nhìn thấy trong Excel")
})

test("không có dòng tiêu đề thì chọn cột bằng tay được", async () => {
  const table = detectTable(await readTable(bytes("1/2/2026;x;-5000\n2/2/2026;y;-6000")))
  assert.equal(isReady(table), false)
  assert.equal(table.rows.length, 2)
  const ready = withColumn(withColumn(table, "date", 0), "amount", 2)
  assert.equal(isReady(ready), true)
  assert.deepEqual(withColumn(ready, "note", 2).columns, { date: 0, note: 2 })
})

test("tên trong file gần giống người đã có thì hỏi lại", async () => {
  const history = [tx(6, 1, 1, { counterparty: "Hùng" }), tx(6, 2, 1, { counterparty: "Mình", walletId: "chung" })]
  const { transactions } = await plan(
    "Ngày;Số tiền;Danh mục;Người vay/cho vay\n01/02/2026;-50000;Cho vay;Hung\n02/02/2026;-20000;Cho vay;Lan\n03/02/2026;10000;Thu nợ;Lân\n04/02/2026;-5000;Cho vay;Minh\n05/02/2026;-7000;Ăn uống;Lân",
    history,
  )
  assert.deepEqual(
    similarPeople(transactions, history, new Set(["w1", "w2"]), "vi").map(({ name, target }) => [name, target]),
    [["Hung", "Hùng"], ["Lân", "Lan"]],
  )
})

test("danh mục nhập từ file vào đúng cha, không chắc thì để ở cấp cao nhất", () => {
  const system = (name: string) => ({ id: name, name, isSystem: true, isActive: true, color: "", icon: "", categoryGroupId: "g", transactionType: 2 })
  const groups = [{ id: "g", name: "g", categories: ["Ăn uống", "Di chuyển", "Nhà cửa", "Hoá đơn & Tiện ích"].map(system) }]
  const parentOf = (name: string, type = 2) => parentForImport(name, type, groups)?.name
  assert.equal(parentOf("Ăn Trưa"), "Ăn uống")
  assert.equal(parentOf("Xăng dầu"), "Di chuyển")
  assert.equal(parentOf("Sửa chữa nhà cửa"), "Nhà cửa")
  assert.equal(parentOf("Hoá đơn điện thoại"), "Hoá đơn & Tiện ích")
  assert.equal(parentOf("Trả Góp"), undefined)
  assert.equal(parentOf("Ăn Trưa", 1), undefined)
})
