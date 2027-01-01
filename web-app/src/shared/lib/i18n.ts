/** Ngôn ngữ của trang: người dùng chọn thì lưu ở cookie (để server đặt được tiêu đề trang), chưa chọn thì theo trình duyệt. */
export type Language = "vi" | "en"

export const LANGUAGE_COOKIE = "lang"

/** Cùng quy tắc với app và API: tiếng Việt, còn lại là tiếng Anh. `browser` là "vi-VN" hoặc cả header Accept-Language. */
export function pickLanguage(saved: string | undefined, browser: string | null | undefined): Language {
  if (saved === "vi" || saved === "en") return saved
  return !browser || /^vi\b/i.test(browser.trim()) ? "vi" : "en"
}

const isBrowser = typeof document !== "undefined"

// Đọc một lần lúc tải trang. Đổi ngôn ngữ thì tải lại trang, nên chữ đặt ở hằng số cấp module vẫn đúng.
export const language: Language = isBrowser
  ? pickLanguage(new RegExp(`(?:^|; )${LANGUAGE_COOKIE}=(\\w+)`).exec(document.cookie)?.[1], navigator.language)
  : "vi"

/** Trang chỉ vẽ ở trình duyệt (xem `Providers`). Thành phần chạy ở server thì dùng `serverText`. */
export const t = (vietnamese: string, english: string) => (language === "vi" ? vietnamese : english)

/** Trình duyệt kiểu Mỹ viết tháng trước ngày. */
export const isMonthFirst = () =>
  new Intl.DateTimeFormat(navigator.language).formatToParts().find((part) => part.type !== "literal")?.type === "month"

/** Cho ngày giờ và con số. Tiếng Anh thì số luôn viết 1,234.5, khớp ô nhập số tiền. */
export const LOCALE = language === "vi" ? "vi-VN" : isMonthFirst() ? "en-US" : "en-GB"

export const formatCount = (value: number) => value.toLocaleString(LOCALE)

/** "1 day", "3 days". Chỉ cho câu tiếng Anh. */
export const plural = (count: number, noun: string) => `${formatCount(count)} ${noun}${count === 1 ? "" : "s"}`

export const monthName = (month: number) => new Intl.DateTimeFormat("en-US", { month: "short" }).format(new Date(2000, month - 1, 1))

export function setLanguage(value: Language) {
  document.cookie = `${LANGUAGE_COOKIE}=${value}; path=/; max-age=31536000; samesite=lax`
  location.reload()
}
