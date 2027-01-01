import LANGUAGES from "../../messages/languages.json" with { type: "json" }

/**
 * Chữ viết ngay trong code bằng tiếng Việt và tiếng Anh. Thứ tiếng khác nằm ở `src/messages/<mã>.json`, tra theo câu tiếng Anh;
 * sinh ra từ thư mục `i18n/` ở gốc repo, đừng sửa tay.
 */
export { LANGUAGES }
export const LANGUAGE_COOKIE = "lang"

/** Cùng quy tắc với `Lang.Parse` bên API. `browser` là "vi-VN" hoặc cả header Accept-Language. */
export function pickLanguage(saved: string | undefined, browser: string | null | undefined): string {
  const supported = (code: string) => LANGUAGES.some((item) => item.code === code)
  if (saved && supported(saved)) return saved
  const first = browser?.split(/[,;]/)[0].trim().toLowerCase()
  if (!first) return "vi"

  const [base, ...rest] = first.split("-")
  const code = base === "zh" && rest.some((part) => ["hant", "tw", "hk", "mo"].includes(part)) ? "zh-Hant" : base
  return supported(code) ? code : "en"
}

// Server đã chọn rồi ghi vào <html lang>, trình duyệt dùng lại để hai bên không bao giờ chọn khác nhau. Đổi ngôn ngữ thì tải
// lại trang, nên chữ đặt ở hằng số cấp module vẫn đúng.
export const language: string = (typeof document !== "undefined" && document.documentElement.lang) || "vi"

export const isRightToLeft = (code: string) => code === "ar" || code === "he"

declare global {
  /** `app/messages/[lang]/route.ts` gán trước khi trang chạy. */
  var __messages: Record<string, string> | undefined
}

interface Plural {
  count: number
  forms: string
}
export interface Message {
  key: string
  values: (string | number)[]
}

/** Đặt trong câu `en`: "1 day", "3 days". Bản dịch tự chia theo cách của từng thứ tiếng. */
export const plural = (count: number, noun: string): Plural => ({ count, forms: `one{# ${noun}} other{# ${noun}s}` })

/** Câu tiếng Anh có kèm giá trị: giữ riêng mẫu câu để tra bản dịch. */
export const en = (text: TemplateStringsArray, ...values: (string | number | null | undefined | Plural)[]): Message => ({
  key: text.reduce((key, part, index) => {
    const value = values[index - 1]
    return `${key}{${index - 1}${value && typeof value === "object" ? `, plural, ${value.forms}` : ""}}${part}`
  }),
  values: values.map((value) => (value && typeof value === "object" ? value.count : (value ?? ""))),
})

const rules = new Map<string, Intl.PluralRules>()

/** Điền giá trị vào mẫu câu kiểu ICU, chỉ gồm `{0}` và `{0, plural, one{…} other{…}}`. */
export function fill(template: string, values: (string | number)[], code: string): string {
  let result = ""
  for (let index = 0; index < template.length; index++) {
    if (template[index] !== "{") {
      result += template[index]
      continue
    }
    const close = closingBrace(template, index)
    const [name, kind] = template.slice(index + 1, close).split(",", 2)
    const value = values[Number(name)]
    if (kind === undefined) result += value
    else {
      const forms = new Map<string, string>()
      for (let at = template.indexOf("{", index + 1); at > 0 && at < close; at = template.indexOf("{", closingBrace(template, at))) {
        forms.set(/(\S+)\s*$/.exec(template.slice(index, at))![1], template.slice(at + 1, closingBrace(template, at)))
      }
      if (!rules.has(code)) rules.set(code, new Intl.PluralRules(code))
      const form = forms.get(`=${value}`) ?? forms.get(rules.get(code)!.select(Number(value))) ?? forms.get("other") ?? ""
      result += fill(form.replaceAll("#", formatCount(Number(value))), values, code)
    }
    index = close
  }
  return result
}

function closingBrace(text: string, open: number): number {
  for (let index = open, depth = 0; index < text.length; index++) {
    if (text[index] === "{") depth++
    if (text[index] === "}" && --depth === 0) return index
  }
  throw new Error(`Thiếu dấu đóng ngoặc: ${text}`)
}

export function translate(code: string, messages: Record<string, string> | undefined, vietnamese: string, english: string | Message): string {
  if (code === "vi") return vietnamese
  const { key, values } = typeof english === "string" ? { key: english, values: [] } : english
  const translated = messages?.[key]
  return values.length === 0 ? (translated ?? key) : fill(translated ?? key, values, translated ? code : "en")
}

/** Trang chỉ vẽ ở trình duyệt (xem `Providers`). Thành phần chạy ở server thì dùng `serverText`. */
export const t = (vietnamese: string, english: string | Message) => translate(language, globalThis.__messages, vietnamese, english)

/** Trình duyệt kiểu Mỹ viết tháng trước ngày. */
export const isMonthFirst = () =>
  new Intl.DateTimeFormat(navigator.language).formatToParts().find((part) => part.type !== "literal")?.type === "month"

/**
 * Cho ngày giờ và con số. Cùng thứ tiếng với trình duyệt thì theo cả nước của trình duyệt (es-MX viết số khác es-ES). Luôn dùng
 * chữ số 0-9. Tiếng Anh thì số luôn viết 1,234.5.
 */
export const LOCALE = localeOf(language)

function localeOf(code: string): string {
  if (code === "vi") return "vi-VN"
  if (code === "en") return isMonthFirst() ? "en-US" : "en-GB"
  const exact = navigator.languages?.find((item) => pickLanguage(undefined, item) === code)
  return new Intl.Locale(exact ?? code, { numberingSystem: "latn" }).toString()
}

export const formatCount = (value: number) => value.toLocaleString(LOCALE)

/** Tên tháng viết tắt, dùng ngoài tiếng Việt. */
export const monthName = (month: number) => new Intl.DateTimeFormat(LOCALE, { month: "short" }).format(new Date(2000, month - 1, 1))

export function setLanguage(value: string) {
  document.cookie = `${LANGUAGE_COOKIE}=${value}; path=/; max-age=31536000; samesite=lax`
  location.reload()
}
