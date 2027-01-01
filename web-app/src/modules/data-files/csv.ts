import { language } from "../../shared/lib/i18n.ts"
import type { Cell, Table } from "./cell.ts"

/** Đọc CSV, tự nhận dấu ngăn cột: Excel bản tiếng Việt xuất bằng dấu chấm phẩy. */
export function readCsv(text: string): Table {
  const separator = separatorOf(text)
  const rows: Table = []
  let row: string[] = []
  let field = ""
  let quoted = false

  const endField = () => {
    row.push(field)
    field = ""
  }

  for (let i = 0; i < text.length; i++) {
    const char = text[i]
    if (quoted) {
      if (char !== '"') field += char
      else if (text[i + 1] === '"') {
        field += '"'
        i++
      } else quoted = false
    } else if (char === '"' && !field) quoted = true
    else if (char === separator) endField()
    else if (char === "\n" || char === "\r") {
      if (char === "\r" && text[i + 1] === "\n") i++
      endField()
      rows.push(row)
      row = []
    } else field += char
  }
  if (field || row.length > 0) {
    endField()
    rows.push(row)
  }
  return rows
}

function separatorOf(text: string): string {
  const counts: Record<string, number> = { ",": 0, ";": 0, "\t": 0 }
  let quoted = false
  let lines = 0
  for (let i = 0; i < text.length && lines < 20; i++) {
    const char = text[i]
    if (char === '"') quoted = !quoted
    if (quoted) continue
    if (char === "\n") lines++
    if (char in counts) counts[char]++
  }
  // Số tiền "35,5" cũng có dấu phẩy, nên có chấm phẩy hay tab đều đặn thì ưu tiên chúng.
  if (counts["\t"] > 0 && counts["\t"] >= lines) return "\t"
  if (counts[";"] > 0 && counts[";"] >= lines) return ";"
  return ","
}

const two = (value: number) => String(value).padStart(2, "0")

function textOf(cell: Cell): string {
  if (cell === null) return ""
  // Bản tiếng nước ngoài ghi năm trước: 03/04 mỗi nước đọc một kiểu.
  if (cell instanceof Date && language !== "vi") return `${cell.getFullYear()}-${two(cell.getMonth() + 1)}-${two(cell.getDate())}`
  if (cell instanceof Date) return `${two(cell.getDate())}/${two(cell.getMonth() + 1)}/${cell.getFullYear()}`
  // Không phân cách nghìn: "150.000" dễ bị đọc nhầm thành số thập phân khi mở CSV.
  if (typeof cell === "number") return Number.isInteger(cell) ? String(cell) : cell.toFixed(2)
  return /[",\r\n]/.test(cell) ? `"${cell.replaceAll('"', '""')}"` : cell
}

/** BOM ở đầu để Excel nhận đúng file là UTF-8, không thì chữ có dấu hiện thành ký tự lạ. */
export const writeCsv = (rows: Table) => `\uFEFF${rows.map((row) => `${row.map(textOf).join(",")}\n`).join("")}`
