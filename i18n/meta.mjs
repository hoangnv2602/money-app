// Tên và cách viết ngày, số của một thứ tiếng, lấy từ dữ liệu Intl của Node.
const NAMES = { zh: "简体中文", "zh-Hant": "繁體中文", id: "Bahasa Indonesia", pt: "Português (Brasil)" }

export function metaOf(code) {
  const name = new Intl.DisplayNames(code, { type: "language" }).of(code)
  const number = new Intl.NumberFormat(code, { numberingSystem: "latn", useGrouping: "always" }).formatToParts(1234567.5)
  const symbol = (type) => number.find((part) => part.type === type).value
  const pattern = (options) =>
    new Intl.DateTimeFormat(code, { ...options, numberingSystem: "latn", calendar: "gregory" })
      .formatToParts(new Date(2026, 10, 22))
      .map(({ type, value }) => ({ year: "yyyy", month: "MM", day: "dd" })[type] ?? (type === "literal" ? value.replace(/[\u200e\u200f]/g, "").replace(/\p{L}+/gu, "'$&'") : ""))
      .join("")
  return {
    name: NAMES[code] ?? name.charAt(0).toLocaleUpperCase(code) + name.slice(1),
    date: pattern({ day: "2-digit", month: "2-digit", year: "numeric" }),
    shortDate: pattern({ day: "2-digit", month: "2-digit" }),
    decimal: symbol("decimal"),
    group: symbol("group"),
  }
}
