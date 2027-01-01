/** Chữ thường, bỏ dấu: "Đi chợ" thành "di cho". Dấu của chữ Nhật, Thái thì giữ: bỏ đi là ra từ khác. */
export const fold = (text: string) => text.toLowerCase().normalize("NFD").replace(/[\u0300-\u036f]/g, "").normalize("NFC").replaceAll("đ", "d")

/** Có chứa nguyên cụm từ này không. Gõ có dấu thì so có dấu ("bán" khác "bạn"), gõ không dấu thì bỏ dấu cả hai. */
export function containsPhrase(text: string, phrase: string, ignoreAccents = false): boolean {
  // Nhật, Trung, Hàn, Thái viết liền hoặc dính trợ từ, không có ranh giới từ.
  if (/[\u0e00-\u0e7f\u3040-\u30ff\u4e00-\u9fff\uac00-\ud7af]/.test(phrase)) {
    return text.toLowerCase().normalize("NFC").includes(phrase.toLowerCase().normalize("NFC").trim())
  }
  const haystack = ignoreAccents ? fold(text) : text.toLowerCase().normalize("NFC")
  let needle = phrase.toLowerCase().normalize("NFC").trim()
  if (fold(haystack) === haystack) needle = fold(needle)
  if (!needle) return false
  const escaped = needle.replace(/[.*+?^${}()|[\]\\]/g, "\\$&")
  // Tiếng châu Âu thì nhận cả số nhiều: "2 cafés".
  return new RegExp(`(?<![\\p{L}\\d])${escaped}${ignoreAccents ? "(?:e?s)?" : ""}(?![\\p{L}\\d])`, "u").test(haystack)
}

export const wordsOf = (text: string) => new Set(fold(text).match(/[\p{L}\p{M}\d]+/gu) ?? [])
