import { isRightToLeft, language, LOCALE } from "../lib/i18n.ts"

const format = new Intl.NumberFormat(LOCALE, { maximumFractionDigits: 2 })

/** Giữa câu viết từ phải sang trái (Ả Rập, Do Thái), dấu trừ và đơn vị tiền bị đảo chỗ: "-50 USD" thành "USD 50-". */
const leftToRight = (text: string) => (isRightToLeft(language) ? `\u2066${text}\u2069` : text)

/** "1.234.567 đ", còn loại tiền khác thì ghi mã: "735 USD". Dấu trừ viết liền số. */
export function formatMoney(amount: number, currency: string): string {
  return leftToRight(`${format.format(amount)} ${currency === "VND" ? "đ" : currency}`)
}

const hasDecimals = (currency: string) => !["VND", "JPY", "KRW", "IDR", "CLP"].includes(currency)

/** Số trung bình chia ra có phần lẻ, mà tiền đồng hay yên thì không. */
export const formatAverage = (amount: number, currency: string) => formatMoney(hasDecimals(currency) ? amount : Math.round(amount), currency)

export function formatSigned(amount: number, currency: string, incoming: boolean): string {
  const text = formatMoney(Math.abs(amount), currency)
  if (amount === 0) return text
  return leftToRight(incoming ? `+${text}` : `-${text}`)
}

const separator = (type: "decimal" | "group") => format.formatToParts(1234567.5).find((part) => part.type === type)?.value
const DECIMAL = separator("decimal") ?? "."
const GROUP = separator("group") ?? " "

/**
 * Chuỗi thô của ô số tiền: chỉ có chữ số và nhiều nhất một dấu chấm thập phân ("1234.5").
 *
 * Thứ tiếng viết phần lẻ bằng dấu chấm thì không phải đoán gì. Còn lại (Việt, Đức, Tây Ban Nha...) trên màn hình dấu chấm ngăn hàng nghìn, dấu phẩy là phần lẻ. `typedDot` là khi người
 * dùng vừa gõ phím chấm: với tiền đồng đó là thói quen ngăn hàng nghìn nên bỏ qua, với đô la
 * đó là phần lẻ — bỏ qua thì 12.5 thành 125 mà không ai hay.
 */
export function parseAmountInput(text: string, currency: string, typedDot = false, caret = text.length): string {
  let source = text
  if (DECIMAL === "," && typedDot && currency !== "VND" && !text.includes(",")) {
    source = `${text.slice(0, caret - 1)},${text.slice(caret)}`
  }

  const [whole, ...rest] = source.replace(DECIMAL === "," ? /[^\d,]/g : /[^\d.]/g, "").split(DECIMAL)
  const digits = whole.replace(/^0+(?=\d)/, "").slice(0, 15)
  if (rest.length === 0) return digits
  return `${digits || "0"}.${rest.join("").slice(0, 2)}`
}

/** Số dán từ nơi khác: "12.50" là mười hai rưỡi, không phải một nghìn hai trăm rưỡi. */
export function parsePastedAmount(text: string): string {
  const value = text.trim().replace(/[^\d.,]/g, "")
  const decimal = /^(.*)[.,](\d{1,2})$/.exec(value)
  const whole = (decimal ? decimal[1] : value).replace(/[.,]/g, "").replace(/^0+(?=\d)/, "").slice(0, 15)
  return decimal ? `${whole || "0"}.${decimal[2]}` : whole
}

export function displayAmountInput(raw: string): string {
  if (!raw) return ""
  const [whole, fraction] = raw.split(".")
  const grouped = whole.replace(/\B(?=(\d{3})+$)/g, GROUP)
  return fraction === undefined ? grouped : `${grouped}${DECIMAL}${fraction}`
}

const short = new Intl.NumberFormat(LOCALE, { notation: "compact", maximumFractionDigits: 1 })
const compact = new Intl.NumberFormat(LOCALE, { maximumFractionDigits: 1 })

/** Ô lịch chỉ rộng cỡ ngón tay nên viết tắt: "+1,2tr". Giống `compactAmount` bên app. */
export function formatCompact(amount: number): string {
  const sign = amount === 0 ? "" : amount > 0 ? "+" : "-"
  const value = Math.abs(amount)
  if (language !== "vi" && language !== "en") return leftToRight(sign + short.format(value))
  const [scaled, unit] = value >= 1e9 ? [value / 1e9, language === "vi" ? "tỷ" : "B"] : value >= 1e6 ? [value / 1e6, language === "vi" ? "tr" : "M"] : value >= 1e3 ? [value / 1e3, "k"] : [value, ""]
  return `${sign}${compact.format(scaled)}${unit}`
}
