/** Chữ không tách được dấu bằng Unicode. */
const PLAIN: Record<string, string> = { đ: "d", ł: "l", ı: "i", ø: "o", ى: "ي", ة: "ه" }

/** Chữ thường, bỏ dấu: "Đi chợ" thành "di cho". Dấu của chữ Nhật, Thái thì giữ: bỏ đi là ra từ khác. */
export const fold = (text: string) => text.toLowerCase().normalize("NFD").replace(/[\u0300-\u036f\u064b-\u065f\u0670]/g, "").normalize("NFC").replace(/[đłıøىة]/g, (char) => PLAIN[char])

/** Mạo từ, giới từ viết dính đầu từ: "הקפה", "بالكهرباء". */
const prefixOf = (needle: string) =>
  /[\u0590-\u05ff]/.test(needle) ? "[הבלומשכ]{0,2}" : /[\u0600-\u06ff]/.test(needle) ? "(?:[وفبكل]?ال|لل|[وبل])?" : ""

/** Có chứa nguyên cụm từ này không. Gõ có dấu thì so có dấu ("bán" khác "bạn"), gõ không dấu thì bỏ dấu cả hai. Từ khoá kết thúc bằng `*` là gốc từ: "продукт*" khớp "продукты". */
export function containsPhrase(text: string, phrase: string, ignoreAccents = false): boolean {
  // Nhật, Trung, Hàn, Thái viết liền hoặc dính trợ từ, không có ranh giới từ.
  if (/[\u0e00-\u0e7f\u3040-\u30ff\u4e00-\u9fff\uac00-\ud7af]/.test(phrase)) {
    return text.toLowerCase().normalize("NFC").includes(phrase.toLowerCase().normalize("NFC").trim())
  }
  const haystack = ignoreAccents ? fold(text) : text.toLowerCase().normalize("NFC")
  let needle = phrase.toLowerCase().normalize("NFC").trim()
  if (fold(haystack) === haystack) needle = fold(needle)
  if (!needle) return false
  const isStem = ignoreAccents && needle.endsWith("*")
  if (isStem) needle = needle.slice(0, -1)
  const escaped = needle.replace(/[.*+?^${}()|[\]\\]/g, "\\$&")
  // Tiếng châu Âu thì nhận cả số nhiều: "2 cafés".
  const ending = isStem ? "\\p{L}*" : ignoreAccents ? "(?:e?s)?" : ""
  return new RegExp(`(?<![\\p{L}\\d])${ignoreAccents ? prefixOf(needle) : ""}${escaped}${ending}(?![\\p{L}\\d])`, "u").test(haystack)
}

export const wordsOf = (text: string) => new Set(fold(text).match(/[\p{L}\p{M}\d]+/gu) ?? [])
