import { fold } from "../../shared/utils/vietnamese.ts"
import type { Cell, Table } from "./cell.ts"
import { HEADER } from "./exportRows.ts"
import { en, t } from "../../shared/lib/i18n.ts"

/** Những thông tin nhận từ file. Tên cột so sau khi bỏ dấu, xếp từ rõ nghĩa nhất. */
export const FIELDS = [
  { key: "date", label: t("Ngày", "Date"), names: ["ngay giao dich", "ngay", "ngay thang", "date", "transaction date", "thoi gian", "time"] },
  { key: "amount", label: t("Số tiền", "Amount"), names: ["so tien", "amount", "gia tri", "value", "tien", "money"] },
  { key: "moneyIn", label: t("Tiền vào", "Money in"), names: ["so tien thu", "tien vao", "khoan thu", "thu", "ghi co", "income", "credit", "money in"] },
  { key: "moneyOut", label: t("Tiền ra", "Money out"), names: ["so tien chi", "tien ra", "khoan chi", "chi", "ghi no", "expense", "debit", "money out"] },
  { key: "type", label: t("Loại (thu/chi)", "Type (income/expense)"), names: ["loai giao dich", "loai", "thu chi", "transaction type", "type"] },
  { key: "category", label: t("Danh mục", "Category"), names: ["danh muc", "hang muc con", "hang muc", "hang muc cha", "nhom", "category", "subcategory"] },
  { key: "wallet", label: t("Ví", "Wallet"), names: ["vi", "tai khoan", "ten vi", "wallet", "account"] },
  { key: "currency", label: t("Loại tiền", "Currency"), names: ["don vi tien", "don vi tien te", "loai tien", "loai tien te", "tien te", "currency"] },
  { key: "note", label: t("Ghi chú", "Note"), names: ["ghi chu", "dien giai", "noi dung", "mo ta", "note", "notes", "description", "memo"] },
  { key: "person", label: t("Người vay/cho vay", "Borrower/Lender"), names: ["nguoi vay cho vay", "nguoi vay", "nguoi cho vay", "doi tuong", "borrower lender", "person", "with"] },
  { key: "dueDate", label: t("Hạn trả", "Due date"), names: ["han tra", "ngay hen tra", "due date"] },
] as const

export type FieldKey = (typeof FIELDS)[number]["key"]
export type Columns = Partial<Record<FieldKey, number>>

/** Bảng đã biết dòng tiêu đề nằm đâu và cột nào là gì. */
export interface ImportTable {
  headers: string[]
  rows: Table
  /** Số thứ tự của dòng dữ liệu đầu tiên trong file, để báo lỗi đúng dòng. */
  firstLine: number
  columns: Columns
}

export const isReady = ({ columns }: ImportTable) =>
  columns.date !== undefined && (columns.amount ?? columns.moneyIn ?? columns.moneyOut) !== undefined

/** "Số tiền (VND)" thành "so tien". */
export const normalizeName = (text: string) =>
  fold(text)
    .replace(/\([^)]*\)/g, " ")
    .replace(/[^\p{L}\p{N}]+/gu, " ")
    .trim()

/** Phần mềm khác hay chèn tên báo cáo lên trên, nên tìm dòng tiêu đề trong 20 dòng đầu. */
export function detectTable(table: Table): ImportTable {
  let headerIndex = -1
  let columns: Columns = {}
  table.slice(0, 20).forEach((row, index) => {
    const found = matchColumns(row)
    const count = Object.keys(found).length
    if (count >= 2 && count > Object.keys(columns).length) {
      headerIndex = index
      columns = found
    }
  })

  const width = table.reduce((max, row) => Math.max(max, row.length), 0)
  const header = table[headerIndex] ?? []
  return {
    headers: Array.from({ length: width }, (_, index) => String(header[index] ?? "").trim() || t(`Cột ${index + 1}`, en`Column ${index + 1}`)),
    rows: table.slice(headerIndex + 1),
    firstLine: headerIndex + 2,
    columns,
  }
}

/** Mỗi cột chỉ làm một việc: gán sang chỗ mới thì chỗ cũ bỏ trống. */
export function withColumn(table: ImportTable, field: FieldKey, column: number | null): ImportTable {
  const columns = Object.fromEntries(Object.entries(table.columns).filter(([key, value]) => key !== field && value !== column)) as Columns
  if (column !== null) columns[field] = column
  return { ...table, columns }
}

/** Tên cột trong file chính trang này xuất ra, ở thứ tiếng đang dùng. */
function ownHeader(key: FieldKey): string {
  const index = (["date", "wallet", "type", "category", "amount", "currency", "note", "person", "dueDate"] as FieldKey[]).indexOf(key)
  return index < 0 ? "" : normalizeName(HEADER[index])
}

function matchColumns(row: Cell[]): Columns {
  const names = row.map((cell) => (typeof cell === "string" ? normalizeName(cell) : ""))
  const found: Columns = {}
  for (const field of FIELDS) {
    for (const name of [...field.names, ownHeader(field.key)]) {
      const index = name ? names.indexOf(name) : -1
      if (index >= 0 && !Object.values(found).includes(index)) {
        found[field.key] = index
        break
      }
    }
  }
  // Đã có một cột số tiền thì "Thu"/"Chi" là thứ khác (tổng, cờ đánh dấu).
  if (found.amount !== undefined) {
    delete found.moneyIn
    delete found.moneyOut
  }
  return found
}
