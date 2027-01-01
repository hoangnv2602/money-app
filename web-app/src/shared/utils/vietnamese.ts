/** Chữ thường, bỏ dấu: "Đi chợ" thành "di cho". */
export const fold = (text: string) => text.toLowerCase().normalize("NFD").replace(/\p{M}/gu, "").replaceAll("đ", "d")

/** Có chứa nguyên cụm từ này không. Gõ có dấu thì so có dấu ("bán" khác "bạn"), gõ không dấu thì bỏ dấu cả hai. */
export function containsPhrase(text: string, phrase: string, ignoreAccents = false): boolean {
  const haystack = ignoreAccents ? fold(text) : text.toLowerCase().normalize("NFC")
  let needle = phrase.toLowerCase().normalize("NFC").trim()
  if (fold(haystack) === haystack) needle = fold(needle)
  if (!needle) return false
  const escaped = needle.replace(/[.*+?^${}()|[\]\\]/g, "\\$&")
  // Tiếng Nhật viết liền, không có ranh giới từ.
  if (/[\u3040-\u30ff\u4e00-\u9fff]/.test(needle)) return haystack.includes(needle)
  // Tiếng châu Âu thì nhận cả số nhiều: "2 cafés".
  return new RegExp(`(?<![\\p{L}\\d])${escaped}${ignoreAccents ? "(?:e?s)?" : ""}(?![\\p{L}\\d])`, "u").test(haystack)
}

export const wordsOf = (text: string) => new Set(fold(text).match(/[\p{L}\d]+/gu) ?? [])
