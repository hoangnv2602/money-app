import { language as currentLanguage } from "../../shared/lib/i18n.ts"
import LANGUAGES from "./quickEntryLanguages.json" with { type: "json" }

/** Bản sao của `QuickEntryParser` bên app, sửa quy tắc thì sửa cả hai. Đọc câu kiểu "cà phê 35k hôm qua". */
export interface QuickEntry {
  /** 0 = chưa thấy số tiền. */
  amount: number
  /** Những loại tiền mà ký hiệu người dùng gõ có thể chỉ: "$" là đô la của nhiều nước. Không có = câu không nói loại tiền. */
  currencies?: string[]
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
  String.raw`${START}(\d+(?:[.,]\d+)*)\s*(nghìn|nghin|ngàn|ngan|triệu|trieu|đồng|dong|vnd|usd|eur|gbp|dollars?|bucks?|euros?|pounds?|quid|tỷ|tỉ|ty|tr|củ|k|đ|d|[$€£])(?:(\d{1,3})|\s*(rưỡi|ruoi))?${END}`,
  "giu",
)
// "$12.50", "£1.5k". "m" chỉ là triệu khi đứng sau ký hiệu tiền: "vải 5m" là năm mét.
const SYMBOL_FIRST = regex(String.raw`${START}[a-z]{0,2}[$€£¥₹]\s*(\d+(?:[.,]\d+)*)(k|m)?${END}`, "giu")
const BARE = regex(String.raw`${START}(\d+(?:[.,]\d+)*)(?![\p{L}\d/])`, "giu")

const RELATIVE_DAY = regex(String.raw`${START}(?:(hôm|hom)\s+(nay|qua|kia)|(sáng|trưa|chiều|tối)\s+qua)${END}`)
const ENGLISH_DAY = regex(String.raw`${START}(?:(today)|((?:the\s+)?day\s+before\s+yesterday)|yesterday|last\s+night)${END}`)
const ENGLISH_WEEKDAYS = ["sunday", "monday", "tuesday", "wednesday", "thursday", "friday", "saturday"]
const ENGLISH_WEEKDAY = regex(String.raw`${START}(?:on\s+|(last)\s+)?(${ENGLISH_WEEKDAYS.join("|")})${END}`)
// Chỉ nhận "thứ" có dấu: "thu 2 triệu" là thu nhập, không phải thứ Hai.
const WEEKDAY = regex(String.raw`${START}(?:thứ\s*([2-7])|(chủ nhật))${END}`)
const CALENDAR_DAY = regex(String.raw`(?<![\p{L}\d/])(\d{1,2})/(\d{1,2})(?:/(\d{4}))?(?![\p{L}\d/])`)

const NAME = String.raw`(\p{L}+(?:\s+\p{L}+){0,3}?)`
const REASON = String.raw`(?:\s+for\s.*)?$`
const DEBTS: [RegExp, string][] = [
  [regex(String.raw`^cho\s+${NAME}\s+(?:vay|mượn|muon)${END}`), "Cho vay"],
  [regex(String.raw`^cho\s+(?:vay|mượn|muon)\s+${NAME}$`), "Cho vay"],
  [regex(String.raw`^(?:trả|tra)\s+(?:nợ|no)\s+(?:cho\s+)?${NAME}$`), "Trả nợ"],
  [regex(String.raw`^(?:thu|đòi)\s+(?:nợ|no)\s+(?:của\s+)?${NAME}$`), "Thu nợ"],
  [regex(String.raw`^${NAME}\s+(?:trả|tra)\s+(?:nợ|no)${END}`), "Thu nợ"],
  [regex(String.raw`^(?:đi\s+)?(?:vay|mượn|muon)\s+(?:của\s+)?${NAME}$`), "Đi vay"],
  [regex(String.raw`^(?:i\s+)?(?:lent|lend|loaned)\s+(?:to\s+)?${NAME}${REASON}`), "Cho vay"],
  [regex(String.raw`^(?:i\s+)?borrow(?:ed)?\s+(?:money\s+)?from\s+${NAME}${REASON}`), "Đi vay"],
  [regex(String.raw`^(?:i\s+)?(?:repaid|repay|paid\s+back|pay\s+back)\s+${NAME}${REASON}`), "Trả nợ"],
  [regex(String.raw`^(?:i\s+)?(?:paid|pay)\s+${NAME}\s+back${REASON}`), "Trả nợ"],
  [regex(String.raw`^${NAME}\s+(?:paid\s+(?:me\s+)?back|repaid(?:\s+me)?)${REASON}`), "Thu nợ"],
]

interface LanguageData {
  debts: string[][]
  scales: Record<string, number>
  money: string
  days: (string | number)[][]
  weekdays: string[]
  before: string
  lastBefore: string
  lastAfter: string
  months: string[]
  dangling: string
  /** "1 250 €": nghìn cách nhau bằng dấu cách. */
  spaced?: boolean
  /** "14.3." là ngày 14 tháng 3. */
  dotted?: boolean
  /** Viết liền không dấu cách, như tiếng Nhật, Hàn, Trung, Thái. */
  joined?: boolean
  /** Chữ dính sau ngày, bỏ cùng với ngày: "昨日の". */
  dayTail?: string
  /** "上周三" là thứ Tư của tuần trước, không phải thứ Tư gần nhất. */
  lastWeek?: string
  /** "március 14.": tháng đứng trước ngày. */
  monthFirst?: boolean
  /** Đưa tên người về dạng gốc: "Annának" bỏ đuôi còn "Anná", tên thật là "Anna". */
  nameFix?: string[][]
  keywords: Record<string, string[]>
}

const { common, currencies, symbols, ...languages } = LANGUAGES
const NEVER = "(?!)"
const anyOf = (list: string[]) => list.map((item) => `(${item})`).join("|")

/**
 * "8万5千円", "1万2000円", "1만 2천원", "1.5万", "¥850", "NT$120".
 * Nhóm: ký hiệu đứng trước, số, hàng, phần còn lại, hàng của phần còn lại, đơn vị đứng sau.
 */
function joinedAmount(data: LanguageData) {
  const scales = Object.keys(data.scales).join("|")
  const before = String.raw`(?<!\p{L})(?:[a-z]{0,2}\$|${symbols.before})|[$€£¥₩฿]`
  const rest = String.raw`(?:\s+(?=\d[\d,]*\s*(?:${scales}|${data.money})))?(\d[\d,]*)\s*(${scales})?`
  return regex(String.raw`(${before})?\s*(\d[\d,]*(?:\.\d+)?)(?:\s*(${scales}|k(?![a-z]))(?:${rest})?)?\s*(${data.money}|(?:${symbols.after})(?!\p{L}))?`, "giu")
}

/** Dựng biểu thức cho một thứ tiếng từ `i18n/quick-entry/languages.json`. */
function compile(data: LanguageData) {
  const [start, end, gap] = data.joined ? ["", "", String.raw`\s*`] : [START, END, String.raw`\s+`]
  const before = data.before ? `(?:(?:${data.before})${gap})?` : ""
  const dayEnd = data.joined ? (data.dayTail ?? "") : end
  const number = data.spaced ? String.raw`\d{1,3}(?:\s\d{3})+(?:[.,]\d+)?(?!\d)|\d+(?:[.,]\d+)*` : String.raw`\d+(?:[.,]\d+)*`
  const scales = Object.entries(data.scales).map(([pattern, value]) => ({ pattern: regex(`^(?:${pattern})$`), value }))
  return {
    joined: data.joined ?? false,
    days: data.days.map(([pattern, days]) => [regex(`${start}(?:${pattern})${dayEnd}`), Number(days)] as const),
    weekday: regex(`${start}${before}(?:(${data.lastBefore || NEVER})${gap})?(?:${anyOf(data.weekdays)})(?:${gap}(${data.lastAfter || NEVER}))?${dayEnd}`),
    lastWeek: data.lastWeek ? regex(`^(?:${data.lastWeek})`) : null,
    monthName: data.months.length === 0 ? null : regex(String.raw`${start}${before}(?<!\d)(\d{1,2})(?:er|\.|º)?${gap}(?:de\s+)?(?:${anyOf(data.months)})(?:${gap}(?:de\s+)?(2[05]\d{2}))?${end}`),
    monthDay: data.monthFirst ? regex(String.raw`${start}(?:${anyOf(data.months)})\s+(\d{1,2})(?:\.|-?\p{L}{2,3}(?!\p{L}))?${end}`) : null,
    dayFirst: data.months.length === 0 ? null : regex(String.raw`(?<![${data.joined ? "" : String.raw`\p{L}`}\d/.,])${before}(\d{1,2})/(\d{1,2})(?:/(\d{4}))?(?![${data.joined ? "" : String.raw`\p{L}`}\d/])`),
    dotted: data.dotted ? regex(String.raw`${START}${before}(\d{1,2})\.(\d{1,2})\.(\d{4})?(?!\d)`) : null,
    amount: data.joined ? joinedAmount(data) : regex(
      String.raw`${START}(?:(?:[a-z]{0,2}[$€£]|${symbols.before})\s*)?(${number})\s*(?:€(\d{2})|(${Object.keys(data.scales).join("|")}|k)(?:\s*(?:de\s+)?(?:${data.money}))?|(?:${data.money}))${END}`, "giu"),
    bare: data.joined ? null : regex(String.raw`${START}(?:s/\.?\s*)?(${number})(?![\p{L}\d/])`, "giu"),
    dangling: regex(data.joined ? `(?:${data.dangling})$` : String.raw`\s+(?:${data.dangling})$`),
    debts: data.debts.map(([pattern, name]) => [regex(pattern), name] as const),
    nameOf: (name: string) => (data.nameFix ?? []).reduce((text, [pattern, ending]) => text.replace(regex(pattern), ending), name),
    scaleOf: (unit: string) => (/^k$/i.test(unit) ? 1e3 : (scales.find((scale) => scale.pattern.test(unit))?.value ?? 1)),
  }
}
type Language = ReturnType<typeof compile>

const TYPED_CURRENCIES = (currencies as [string, string[]][]).map(([pattern, codes]) => [regex(String.raw`(?<!\p{L})(?:${pattern})(?!\p{L})`), codes] as const)
/** `money` là đoạn số tiền trong câu: "40 €", "R$ 20". */
const currenciesIn = (money: string) => {
  const text = money.replace(/(\d)\s*[km](?!\p{L})/giu, "$1 ")
  return TYPED_CURRENCIES.find(([pattern]) => pattern.test(text))?.[1]
}

const SPACED_NUMBER = String.raw`\d{1,3}(?:\s\d{3})+(?:[.,]\d+)?(?!\d)|\d+(?:[.,]\d+)*`
const symbolPatterns = new Map<string, RegExp>()
/** "40 zł", "Rp 50.000", "1 500 руб": ký hiệu tiền của mọi nước, câu viết bằng thứ tiếng nào cũng nhận. */
function symbolAmount(currency: string): RegExp {
  const own = (symbols.byWallet as Record<string, string>)[currency]
  const also = own ? `|${own}` : ""
  let pattern = symbolPatterns.get(also)
  if (!pattern) {
    pattern = regex(String.raw`${START}(?:(?:${symbols.before}${also})\s*(\d+(?:[.,]\d+)*)(k|m)?|(${SPACED_NUMBER})\s*(k)?\s*(?:${symbols.after}${also}))${END}`, "giu")
    symbolPatterns.set(also, pattern)
  }
  return pattern
}
// "zh-Hant", "pt_BR" dùng chung từ vựng với "zh", "pt".
const dataOf = (code: string) => (languages as unknown as Record<string, LanguageData | undefined>)[code.split(/[-_]/)[0]]
const compiled = new Map<string, Language | null>()
function languageOf(code: string): Language | null {
  if (!compiled.has(code)) compiled.set(code, dataOf(code) ? compile(dataOf(code)!) : null)
  return compiled.get(code)!
}

/** Từ khoá đoán danh mục, null là thứ tiếng chưa có từ vựng riêng. */
export const keywordsIn = (code: string, name: string) => {
  const data = dataOf(code)
  return data ? [...(data.keywords[name] ?? []), ...((common as Record<string, string[]>)[name] ?? [])] : null
}

/** "3月14日", "3월 14일", "2025/3/14". */
const EAST_ASIAN_DATE = regex(String.raw`(?<![\d/])(?:(\d{4})\s*[年년/]\s*)?(\d{1,2})\s*(?:[月월]\s*(\d{1,2})\s*[日일号號]|/\s*(\d{1,2}))(?![\d/])[のに에]?`)

type Amount = [rest: string, amount: number, currencies?: string[]]

/** Chữ số và ký hiệu của bàn phím châu Á, Ả Rập: "８５０", "๘๕๐", "٨٥٠" thành "850". */
const narrow = (text: string) =>
  text.replace(/[\uff01-\uff5e]/g, (char) => String.fromCharCode(char.charCodeAt(0) - 0xfee0)).replaceAll("￥", "¥").replaceAll("\u3000", " ").replaceAll("、", ",").replaceAll("。", ".")
    .replace(/[\u0e50-\u0e59\u0660-\u0669\u06f0-\u06f9]/g, (digit) => String(digit.charCodeAt(0) % 16))
    .replaceAll("٫", ".").replaceAll("٬", ",").replaceAll("،", ",").replace(/[\u200e\u200f\u2066-\u2069]/g, "")
    // "ב50", "ب300": giới từ viết dính vào số.
    .replace(/(?<!\p{L})([בب])-?(?=\d)/gu, "$1 ")

function takeJoinedAmount(sentence: string, local: Language): Amount {
  // "12块5" là mười hai đồng rưỡi.
  const text = sentence.replace(/(\d)\s*([块塊])(\d)[毛角]?(?![\d.,])/gu, "$1.$3$2")
  const all = [...text.matchAll(local.amount)]
  const match = all.filter((item) => item[1] || item[3] || item[6]).at(-1) ?? all.at(-1)
  if (!match) return [text, 0]
  const number = (part: string | undefined) => Number((part ?? "0").replaceAll(",", ""))
  const scale = match[3] ? local.scaleOf(match[3]) : 1
  // "1万5" là một vạn rưỡi.
  const rest = number(match[4]) * (match[5] ? local.scaleOf(match[5]) : match[4]?.length === 1 ? scale / 10 : 1)
  return [text.slice(0, match.index) + text.slice(match.index + match[0].length), number(match[2]) * scale + rest, currenciesIn(`${match[1] ?? ""} ${match[6] ?? ""}`)]
}

/** Tiếng Thổ: "i" viết hoa là "İ". */
const capitalize = (text: string, language: string) => (language === "tr" && text.startsWith("i") ? "İ" : text.charAt(0).toUpperCase()) + text.slice(1)
const without = (text: string, match: RegExpExecArray | RegExpMatchArray) =>
  `${text.slice(0, match.index)} ${text.slice(match.index! + match[0].length)}`

function takeDate(text: string, now: Date, monthFirst: boolean, local: Language | null): [string, Date] {
  const at = (year: number, month: number, day: number) =>
    new Date(year, month, day, now.getHours(), now.getMinutes(), now.getSeconds())
  const daysAgo = (days: number) => at(now.getFullYear(), now.getMonth(), now.getDate() - days)

  // Không ghi năm thì hiểu là lần gần nhất đã qua: đầu tháng 1 ghi bù cho 28/12.
  const calendarDay = (day: number, month: number, year?: string) => {
    const real = (date: Date) => date.getDate() === day && date.getMonth() === month - 1
    // Người Thái ghi năm Phật lịch: 2568 là 2025.
    const typedYear = Number(year) > 2400 ? Number(year) - 543 : Number(year)
    let date = at(year ? typedYear : now.getFullYear(), month - 1, day)
    if (real(date) && !year && date > now) date = at(now.getFullYear() - 1, month - 1, day)
    return real(date) ? date : null
  }

  if (local) {
    const cut = (match: RegExpExecArray) => (local.joined ? text.slice(0, match.index) + text.slice(match.index + match[0].length) : without(text, match))
    for (const [pattern, days] of local.days) {
      const match = pattern.exec(text)
      if (match) return [cut(match), daysAgo(days)]
    }
    const weekday = local.weekday.exec(text)
    if (weekday) {
      const target = (weekday.slice(2, 9).findIndex(Boolean) + 1) % 7
      const days = (now.getDay() - target + 7) % 7
      return [cut(weekday), local.lastWeek?.test(weekday[1] ?? "") ? daysAgo(((now.getDay() + 6) % 7) - ((target + 6) % 7) + 7) : daysAgo(days === 0 && (weekday[1] || weekday[9]) ? 7 : days)]
    }
    if (!local.monthName) {
      const match = EAST_ASIAN_DATE.exec(text)
      const date = match && calendarDay(Number(match[3] ?? match[4]), Number(match[2]), match[1])
      if (date) return [cut(match), date]
    } else {
      const written = local.monthDay?.exec(text)
      const writtenDate = written && calendarDay(Number(written[13]), written.slice(1, 13).findIndex(Boolean) + 1)
      if (writtenDate) return [cut(written), writtenDate]
      const named = local.monthName?.exec(text)
      const numeric = local.dotted?.exec(text) ?? local.dayFirst?.exec(text)
      const date = named
        ? calendarDay(Number(named[1]), named.slice(2, 14).findIndex(Boolean) + 1, named[14])
        : numeric && calendarDay(Number(numeric[monthFirst ? 2 : 1]), Number(numeric[monthFirst ? 1 : 2]), numeric[3])
      if (date) return [cut((named ?? numeric)!), date]
    }
  }

  const relative = RELATIVE_DAY.exec(text)
  if (relative) return [without(text, relative), daysAgo({ nay: 0, kia: 2 }[relative[2]?.toLowerCase()] ?? 1)]

  const english = ENGLISH_DAY.exec(text)
  if (english) return [without(text, english), daysAgo(english[1] ? 0 : english[2] ? 2 : 1)]

  const named = ENGLISH_WEEKDAY.exec(text)
  if (named) {
    const days = (now.getDay() - ENGLISH_WEEKDAYS.indexOf(named[2].toLowerCase()) + 7) % 7
    return [without(text, named), daysAgo(days === 0 && named[1] ? 7 : days)]
  }

  const weekday = WEEKDAY.exec(text)
  if (weekday) {
    const target = weekday[1] ? Number(weekday[1]) - 1 : 0
    // Đúng hôm nay là thứ đó thì là hôm nay, còn lại là lần gần nhất đã qua.
    return [without(text, weekday), daysAgo((now.getDay() - target + 7) % 7)]
  }

  const calendar = CALENDAR_DAY.exec(text)
  if (calendar) {
    const date = calendarDay(Number(calendar[monthFirst ? 2 : 1]), Number(calendar[monthFirst ? 1 : 2]), calendar[3])
    if (date) return [without(text, calendar), date]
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

function takeAmount(text: string, currency: string, local: Language | null): Amount {
  if (local?.joined) return takeJoinedAmount(text, local)
  const rounded = (amount: number, match: RegExpMatchArray): Amount => {
    const typed = currenciesIn(match[0])
    // Gõ "$4.50" khi ví đang chọn là ví tiền đồng thì phần lẻ vẫn có nghĩa.
    const isDong = typed ? typed.includes("VND") : currency === "VND"
    return [without(text, match), isDong ? Math.round(amount) : Math.round(amount * 100) / 100, typed]
  }
  const localMatch = local?.amount && [...text.matchAll(local.amount)].at(-1)
  if (local && localMatch) {
    const scale = local.scaleOf(localMatch[3] ?? "")
    const amount = toNumber(localMatch[1].replace(/\s/g, ""), scale > 1) * scale + Number(localMatch[2] ?? 0) / 100
    return rounded(amount, localMatch)
  }

  // Có nhiều số thì số kèm đơn vị mới là tiền ("2 ly cà phê 70k"), không thì lấy số cuối.
  const unitMatch = [...text.matchAll(WITH_UNIT)].at(-1)
  const symbolMatch = [...text.matchAll(SYMBOL_FIRST)].at(-1)
  const typedMatch = [...text.matchAll(symbolAmount(currency))].at(-1)
  if (typedMatch && typedMatch.index >= ((symbolMatch ?? unitMatch)?.index ?? 0)) {
    const unit = (typedMatch[2] ?? typedMatch[4])?.toLowerCase()
    const scale = unit === "k" ? 1e3 : unit === "m" ? 1e6 : 1
    return rounded(toNumber((typedMatch[1] ?? typedMatch[3]).replace(/\s/g, ""), scale > 1) * scale, typedMatch)
  }
  const match = symbolMatch ?? unitMatch ?? [...text.matchAll(local?.bare ?? BARE)].at(-1)
  if (!match) return [text, 0]

  const unit = (symbolMatch ?? unitMatch)?.[2]?.toLowerCase() ?? ""
  const scale = /^(k|ngh[iì]n|ng[aà]n)$/.test(unit) ? 1e3 : /^(tr|triệu|trieu|củ|m)$/.test(unit) ? 1e6 : /^(tỷ|tỉ|ty)$/.test(unit) ? 1e9 : 1

  let amount = toNumber(match[1].replace(/\s/g, ""), scale > 1) * scale
  if (unitMatch && !symbolMatch && scale > 1) {
    // "1tr2" là 1,2 triệu, "1tr250" là 1,25 triệu.
    if (unitMatch[3]) amount += Number(`0.${unitMatch[3]}`) * scale
    if (unitMatch[4]) amount += scale / 2
  }
  // "Cà phê 35" là 35 nghìn: không có khoản nào dưới một nghìn đồng.
  if (!unitMatch && !symbolMatch && currency === "VND" && amount < 1000) amount *= 1000

  return rounded(amount, match)
}

/** `monthFirst`: "3/14" là 14 tháng 3, như ở Mỹ. */
export function parseQuickEntry(text: string, now: Date, currency = "VND", monthFirst = false, language = currentLanguage): QuickEntry {
  const local = languageOf(language)
  // Gõ trên máy Mac có thể ra dấu tách rời, khi đó "hôm" không khớp "hôm".
  // Bỏ ngày trước: "15/12" mà đọc sau thì 12 bị coi là số tiền.
  const [withoutDate, date] = takeDate(local ? narrow(text.normalize("NFC")) : text.normalize("NFC"), now, monthFirst, local)
  const [rest, amount, typed] = takeAmount(withoutDate, currency, local)
  const trimmed = rest.replace(/\s+/g, " ").replace(/^[\s,.;:-]+|[\s,.;:-]+$/g, "")
  // "café por 4 €" còn lại "café por".
  const note = local ? trimmed.replace(local.dangling, "") : trimmed
  const entry = { amount, currencies: typed, date, note: capitalize(note, language) }

  for (const [pattern, debtCategory] of [...(local?.debts ?? []), ...DEBTS]) {
    const person = pattern.exec(note)?.[1]
    if (person) return { ...entry, debtCategory, person: (local?.nameOf(person) ?? person).split(" ").map((part) => capitalize(part, language)).join(" ") }
  }
  return entry
}

interface OwnWallet {
  currency: string
  isDefault: boolean
}

/**
 * Câu nói loại tiền khác với ví đang chọn thì sang ví có loại tiền đó; không có, hoặc người dùng đã tự chọn ví (`keep`), thì trả
 * `from` để quy đổi. `home` là loại tiền của nước người dùng: "$" gõ ở Canada là đô la Canada.
 */
export function walletFor<T extends OwnWallet>(typed: string[] | undefined, current: T, wallets: T[], keep: boolean, home: string): { wallet: T; from?: string } {
  if (!typed || typed.includes(current.currency)) return { wallet: current }
  const ordered = typed.includes(home) ? [home, ...typed] : typed
  if (!keep) {
    for (const code of ordered) {
      const match = wallets.find((item) => item.currency === code && item.isDefault) ?? wallets.find((item) => item.currency === code)
      if (match) return { wallet: match }
    }
  }
  return { wallet: current, from: ordered[0] }
}
