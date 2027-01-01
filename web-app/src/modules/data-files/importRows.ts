import { isBlank, type Cell } from "./cell.ts"
import { TYPE_NAMES } from "./exportRows.ts"
import { normalizeName, type FieldKey, type ImportTable } from "./importTable.ts"
import { dateFromSerial } from "./xlsx.ts"
import { language, t } from "../../shared/lib/i18n.ts"
import { isDebt, TransactionType } from "../../shared/lib/transactionType.ts"

/** Chuyển ví và điều chỉnh số dư làm đổi số dư nhưng không phải thu hay chi. */
export type ImportKind = "normal" | "debt" | "transfer" | "adjustment"

/** Một dòng đọc được từ file, chưa gắn với ví hay danh mục nào. */
export interface ImportRow {
  line: number
  date: Date
  /** Luôn dương; chiều tiền nằm ở `isOutgoing`. */
  amount: number
  /** Null khi file không cho biết là thu hay chi. */
  isOutgoing: boolean | null
  kind: ImportKind
  category: string
  wallet: string
  /** Rỗng khi file không ghi. */
  currency: string
  note: string
  person: string
  dueDate: Date | null
}

export interface ImportIssue {
  line: number
  reason: string
}

const MAX_AMOUNT = 1e13

/** Dòng hỏng thì báo lại chứ không bỏ qua im lặng. */
export function parseRows(table: ImportTable, now: Date): { rows: ImportRow[]; issues: ImportIssue[] } {
  const rows: ImportRow[] = []
  const issues: ImportIssue[] = []

  const cell = (row: Cell[], field: FieldKey): Cell => {
    const index = table.columns[field]
    return index === undefined ? null : (row[index] ?? null)
  }
  const text = (row: Cell[], field: FieldKey) => String(cell(row, field) ?? "").trim()

  const monthFirst = isMonthFirst(table.rows.map((row) => cell(row, "date")))
  // Chỉ khi file có số âm thì số dương mới có nghĩa là tiền vào.
  const hasSigns = table.rows.some((row) => (parseAmount(cell(row, "amount")) ?? 0) < 0)

  table.rows.forEach((row, index) => {
    if (isBlank(row)) return
    const line = table.firstLine + index
    const date = parseDate(cell(row, "date"), monthFirst, now)
    const [signed, columnSaysOutgoing] = amountOf(cell(row, "amount"), cell(row, "moneyIn"), cell(row, "moneyOut"))

    // Dòng tổng cộng ở cuối file: không ngày, không báo lỗi làm người dùng hoang mang.
    if (!date && isSummary(row)) return
    const reason = !date
      ? t("Không đọc được ngày", "Couldn't read the date")
      : signed === null
        ? t("Không đọc được số tiền", "Couldn't read the amount")
        : signed === 0
          ? t("Số tiền bằng 0", "The amount is 0")
          : Math.abs(signed) > MAX_AMOUNT
            ? t("Số tiền quá lớn", "The amount is too large")
            : null
    if (!date || signed === null || reason) {
      issues.push({ line, reason: reason ?? "" })
      return
    }

    const byLabel = typeOf(text(row, "type"))
    const unlabelled = byLabel[0] === "normal" && byLabel[1] === null
    const [kind, labelSaysOutgoing] = (unlabelled && TRANSFER_CATEGORIES.get(normalizeName(text(row, "category")))) || byLabel
    rows.push({
      line,
      date,
      amount: Math.abs(signed),
      isOutgoing: labelSaysOutgoing ?? columnSaysOutgoing ?? (hasSigns || kind !== "normal" ? signed < 0 : null),
      kind,
      category: text(row, "category"),
      wallet: text(row, "wallet"),
      currency: currencyOf(text(row, "currency")),
      note: text(row, "note"),
      person: text(row, "person"),
      dueDate: parseDate(cell(row, "dueDate"), monthFirst, now),
    })
  })
  return { rows, issues }
}

const isSummary = (row: Cell[]) =>
  row.some((cell) => typeof cell === "string" && /^(tong|tong cong|total|so du|cong)\b/.test(normalizeName(cell)))

function amountOf(amount: Cell, moneyIn: Cell, moneyOut: Cell): [number | null, boolean | null] {
  const value = parseAmount(amount)
  if (value !== null) return [value, null]
  const income = Math.abs(parseAmount(moneyIn) ?? 0)
  const expense = Math.abs(parseAmount(moneyOut) ?? 0)
  // Có cả hai thì không biết dòng này là gì, thà báo còn hơn trừ cho nhau.
  if (income > 0 && expense > 0) return [null, null]
  if (income > 0) return [income, false]
  if (expense > 0) return [expense, true]
  return [parseAmount(moneyIn) ?? parseAmount(moneyOut), null]
}

const KINDS: [pattern: RegExp, kind: ImportKind, isOutgoing: boolean | null][] = [
  [/\b(dieu chinh|adjustment)\b/, "adjustment", null],
  [/\b(chuyen di|transfer out)\b/, "transfer", true],
  [/\b(nhan ve|transfer in)\b/, "transfer", false],
  [/\b(chuyen tien|chuyen vi|transfer)\b/, "transfer", null],
  [/\b(cho vay|tra no)\b/, "debt", true],
  [/\b(di vay|thu no)\b/, "debt", false],
  [/\b(vay no|vay muon|debt|loan)\b/, "debt", null],
  [/\b(thu|thu nhap|tien vao|income|credit)\b/, "normal", false],
  [/\b(chi|chi tieu|tien ra|expense|debit)\b/, "normal", true],
]

function kindOf(type: number): [ImportKind, boolean | null] {
  if (type === TransactionType.Income || type === TransactionType.Expense) return ["normal", type === TransactionType.Expense]
  if (type === TransactionType.TransferOut || type === TransactionType.TransferIn) return ["transfer", type === TransactionType.TransferOut]
  // Nhãn không cho biết chiều tiền, dấu của số tiền mới cho biết.
  return [isDebt(type) ? "debt" : "adjustment", null]
}

/** Money Lover không có cột loại giao dịch, chuyển tiền giữa hai ví chỉ nhận ra được bằng tên danh mục. */
const TRANSFER_CATEGORIES = new Map<string, [ImportKind, boolean | null]>([
  ["chi sang so", ["transfer", true]],
  ["thu tu so", ["transfer", false]],
  ["outgoing transfer", ["transfer", true]],
  ["incoming transfer", ["transfer", false]],
])

function typeOf(label: string): [ImportKind, boolean | null] {
  const name = normalizeName(label)
  const own = Object.entries(TYPE_NAMES).find(([, text]) => normalizeName(text) === name)
  if (own && language !== "vi" && language !== "en") return kindOf(Number(own[0]))

  const match = KINDS.find(([pattern]) => pattern.test(name))
  return match ? [match[1], match[2]] : ["normal", null]
}

const CURRENCIES: Record<string, string> = { Đ: "VND", "₫": "VND", VNĐ: "VND", ĐỒNG: "VND", $: "USD", "€": "EUR" }
const currencyOf = (text: string) => CURRENCIES[text.toUpperCase()] ?? text.toUpperCase()

/** "35.000" và "1,250,000" là phân cách nghìn; "12,5" và "1.234,56" có số lẻ. */
export function parseAmount(cell: Cell): number | null {
  if (typeof cell === "number") return cell
  if (typeof cell !== "string") return null

  let text = cell
    .toLowerCase()
    .normalize("NFC")
    .replace(/vnđ|vnd|usd|eur|đồng|[đ₫$€\s]/g, "")
    .replaceAll("−", "-")
  const isNegative = text.startsWith("-") || text.endsWith("-") || text.startsWith("(")
  text = text.replace(/^[-+(]+|[-)]+$/g, "")
  if (!/^\d[\d.,]*$/.test(text)) return null

  const dot = text.lastIndexOf(".")
  const comma = text.lastIndexOf(",")
  const last = Math.max(dot, comma)
  if (last >= 0) {
    const isMixed = dot >= 0 && comma >= 0
    const repeats = text.indexOf(text[last]) !== last
    const looksGrouped = text.length - last - 1 === 3 && last <= 3 && text[0] !== "0"
    const isDecimal = !repeats && (isMixed || !looksGrouped)
    const whole = text.slice(0, last).replace(/[.,]/g, "")
    const rest = text.slice(last + 1)
    text = isDecimal ? `${whole}.${rest || "0"}` : `${whole}${rest}`
  }

  const rounded = Math.round(Number(text) * 100) / 100
  return isNegative ? -rounded : rounded
}

const YEAR_FIRST = /(?<!\d)(\d{4})[-/.](\d{1,2})[-/.](\d{1,2})(?!\d)/
const YEAR_LAST = /(?<!\d)(\d{1,2})[-/.](\d{1,2})[-/.](\d{4}|\d{2})(?!\d)/
const CLOCK = /(?<!\d)(\d{1,2}):(\d{2})(?::\d{2})?\s*(am|pm|sa|ch)?/i

/** 03/04 đọc kiểu nào cũng được, nên phải nhìn cả cột: có dòng nào "12/25" thì cả file ghi tháng trước. */
function isMonthFirst(cells: Cell[]): boolean {
  let monthFirst = false
  for (const cell of cells) {
    const match = typeof cell === "string" && !YEAR_FIRST.test(cell) ? YEAR_LAST.exec(cell) : null
    if (!match) continue
    if (Number(match[1]) > 12) return false
    if (Number(match[2]) > 12) monthFirst = true
  }
  return monthFirst
}

function parseDate(cell: Cell, monthFirst: boolean, now: Date): Date | null {
  if (cell instanceof Date) {
    return atTime(cell.getFullYear(), cell.getMonth() + 1, cell.getDate(), cell.getHours(), cell.getMinutes(), now)
  }
  // Ô ngày mà người dùng để định dạng "Chung" thì chỉ còn số thứ tự ngày.
  if (typeof cell === "number") return cell < 20000 || cell > 80000 ? null : parseDate(dateFromSerial(cell), monthFirst, now)
  if (cell === null) return null

  let parts: [year: number, month: number, day: number]
  const yearFirst = YEAR_FIRST.exec(cell)
  const yearLast = yearFirst ? null : YEAR_LAST.exec(cell)
  if (yearFirst) parts = [Number(yearFirst[1]), Number(yearFirst[2]), Number(yearFirst[3])]
  else if (yearLast) {
    const [first, second, year] = yearLast.slice(1).map(Number)
    parts = [year < 100 ? 2000 + year : year, monthFirst ? first : second, monthFirst ? second : first]
  } else return null

  const clock = CLOCK.exec(cell)
  let hour = Number(clock?.[1] ?? 0)
  const half = clock?.[3]?.toLowerCase()
  if ((half === "pm" || half === "ch") && hour < 12) hour += 12
  if ((half === "am" || half === "sa") && hour === 12) hour = 0
  return atTime(...parts, hour, Number(clock?.[2] ?? 0), now)
}

/**
 * Không ghi giờ thì đặt giữa trưa để đổi múi giờ không nhảy ngày; riêng hôm nay lấy giờ hiện tại, không
 * thì buổi sáng nhập vào thành giao dịch tương lai.
 */
function atTime(year: number, month: number, day: number, hour: number, minute: number, now: Date): Date | null {
  if (year < 1990 || year > 2100 || hour > 23 || minute > 59) return null
  const date = new Date(year, month - 1, day)
  if (date.getMonth() !== month - 1 || date.getDate() !== day) return null
  if (hour !== 0 || minute !== 0) return new Date(year, month - 1, day, hour, minute)

  const noon = new Date(year, month - 1, day, 12)
  return date.toDateString() === now.toDateString() && noon > now ? now : noon
}
