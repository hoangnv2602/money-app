/** Bản sao của `QuickEntryParser` bên app, sửa quy tắc thì sửa cả hai. Đọc câu kiểu "cà phê 35k hôm qua". */
export interface QuickEntry {
  /** 0 = chưa thấy số tiền. */
  amount: number
  date: Date
  note: string
  /** Tên danh mục vay/nợ và tên người, khi câu có dạng "cho Lan vay". */
  debtCategory?: string
  person?: string
}

const START = String.raw`(?<![\p{L}\d.,/])`
const END = String.raw`(?![\p{L}\d])`
const regex = (pattern: string, flags = "iu") => new RegExp(pattern, flags)

// Dài đứng trước ngắn: "tr" đứng trước thì "triệu" bị cắt thành "tr" + "iệu".
const WITH_UNIT = regex(
  String.raw`${START}(\d+(?:[.,]\d+)*)\s*(nghìn|nghin|ngàn|ngan|triệu|trieu|đồng|dong|vnd|usd|tỷ|tỉ|ty|tr|củ|k|đ|d|\$)(?:(\d{1,3})|\s*(rưỡi|ruoi))?${END}`,
  "giu",
)
const BARE = regex(String.raw`${START}(\d+(?:[.,]\d+)*)(?![\p{L}\d/])`, "giu")

const RELATIVE_DAY = regex(String.raw`${START}(?:(hôm|hom)\s+(nay|qua|kia)|(sáng|trưa|chiều|tối)\s+qua)${END}`)
// Chỉ nhận "thứ" có dấu: "thu 2 triệu" là thu nhập, không phải thứ Hai.
const WEEKDAY = regex(String.raw`${START}(?:thứ\s*([2-7])|(chủ nhật))${END}`)
const CALENDAR_DAY = regex(String.raw`(?<![\p{L}\d/])(\d{1,2})/(\d{1,2})(?:/(\d{4}))?(?![\p{L}\d/])`)

const NAME = String.raw`(\p{L}+(?:\s+\p{L}+){0,3}?)`
const DEBTS: [RegExp, string][] = [
  [regex(String.raw`^cho\s+${NAME}\s+(?:vay|mượn|muon)${END}`), "Cho vay"],
  [regex(String.raw`^cho\s+(?:vay|mượn|muon)\s+${NAME}$`), "Cho vay"],
  [regex(String.raw`^(?:trả|tra)\s+(?:nợ|no)\s+(?:cho\s+)?${NAME}$`), "Trả nợ"],
  [regex(String.raw`^(?:thu|đòi)\s+(?:nợ|no)\s+(?:của\s+)?${NAME}$`), "Thu nợ"],
  [regex(String.raw`^${NAME}\s+(?:trả|tra)\s+(?:nợ|no)${END}`), "Thu nợ"],
  [regex(String.raw`^(?:đi\s+)?(?:vay|mượn|muon)\s+(?:của\s+)?${NAME}$`), "Đi vay"],
]

const capitalize = (text: string) => text.charAt(0).toUpperCase() + text.slice(1)
const without = (text: string, match: RegExpExecArray | RegExpMatchArray) =>
  `${text.slice(0, match.index)} ${text.slice(match.index! + match[0].length)}`

function takeDate(text: string, now: Date): [string, Date] {
  const at = (year: number, month: number, day: number) =>
    new Date(year, month, day, now.getHours(), now.getMinutes(), now.getSeconds())
  const daysAgo = (days: number) => at(now.getFullYear(), now.getMonth(), now.getDate() - days)

  const relative = RELATIVE_DAY.exec(text)
  if (relative) return [without(text, relative), daysAgo({ nay: 0, kia: 2 }[relative[2]?.toLowerCase()] ?? 1)]

  const weekday = WEEKDAY.exec(text)
  if (weekday) {
    const target = weekday[1] ? Number(weekday[1]) - 1 : 0
    // Đúng hôm nay là thứ đó thì là hôm nay, còn lại là lần gần nhất đã qua.
    return [without(text, weekday), daysAgo((now.getDay() - target + 7) % 7)]
  }

  const calendar = CALENDAR_DAY.exec(text)
  if (calendar) {
    const [day, month] = [Number(calendar[1]), Number(calendar[2])]
    const real = (date: Date) => date.getDate() === day && date.getMonth() === month - 1
    let date = at(calendar[3] ? Number(calendar[3]) : now.getFullYear(), month - 1, day)
    // Không ghi năm thì hiểu là lần gần nhất đã qua: đầu tháng 1 ghi bù cho 28/12.
    if (real(date) && !calendar[3] && date > now) date = at(now.getFullYear() - 1, month - 1, day)
    if (real(date)) return [without(text, calendar), date]
  }
  return [text, now]
}

/** "35.000" và "1,250,000" là dấu phân cách nghìn; "1,5" là số lẻ. */
function toNumber(text: string, scaled: boolean): number {
  const groups = text.split(/[.,]/)
  if (groups.length === 1) return Number(text)
  const grouped = groups.slice(1).every((group) => group.length === 3) && groups[0].length <= 3
  // "1.500 triệu" không ai viết để nói một nghìn rưỡi triệu.
  if (grouped && !(scaled && groups.length === 2)) return Number(groups.join(""))
  return Number(`${groups.slice(0, -1).join("")}.${groups.at(-1)}`)
}

function takeAmount(text: string, currency: string): [string, number] {
  // Có nhiều số thì số kèm đơn vị mới là tiền ("2 ly cà phê 70k"), không thì lấy số cuối.
  const unitMatch = [...text.matchAll(WITH_UNIT)].at(-1)
  const match = unitMatch ?? [...text.matchAll(BARE)].at(-1)
  if (!match) return [text, 0]

  const unit = unitMatch?.[2].toLowerCase() ?? ""
  const scale = /^(k|ngh[iì]n|ng[aà]n)$/.test(unit) ? 1e3 : /^(tr|triệu|trieu|củ)$/.test(unit) ? 1e6 : /^(tỷ|tỉ|ty)$/.test(unit) ? 1e9 : 1

  let amount = toNumber(match[1], scale > 1) * scale
  if (unitMatch && scale > 1) {
    // "1tr2" là 1,2 triệu, "1tr250" là 1,25 triệu.
    if (unitMatch[3]) amount += Number(`0.${unitMatch[3]}`) * scale
    if (unitMatch[4]) amount += scale / 2
  }
  // "Cà phê 35" là 35 nghìn: không có khoản nào dưới một nghìn đồng.
  if (!unitMatch && currency === "VND" && amount < 1000) amount *= 1000

  return [without(text, match), currency === "VND" ? Math.round(amount) : Math.round(amount * 100) / 100]
}

export function parseQuickEntry(text: string, now: Date, currency = "VND"): QuickEntry {
  // Gõ trên máy Mac có thể ra dấu tách rời, khi đó "hôm" không khớp "hôm".
  // Bỏ ngày trước: "15/12" mà đọc sau thì 12 bị coi là số tiền.
  const [withoutDate, date] = takeDate(text.normalize("NFC"), now)
  const [rest, amount] = takeAmount(withoutDate, currency)
  const note = rest.replace(/\s+/g, " ").replace(/^[\s,.;:-]+|[\s,.;:-]+$/g, "")
  const entry = { amount, date, note: capitalize(note) }

  for (const [pattern, debtCategory] of DEBTS) {
    const person = pattern.exec(note)?.[1]
    if (person) return { ...entry, debtCategory, person: person.split(" ").map(capitalize).join(" ") }
  }
  return entry
}
