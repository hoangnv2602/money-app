const fold = (text: string) => text.toLowerCase().normalize("NFD").replace(/[\u0300-\u036f]/g, "").normalize("NFC").replaceAll("đ", "d")

/** Có chứa nguyên cụm từ này không. Gõ có dấu thì so có dấu, gõ không dấu thì bỏ dấu cả hai. */
export function containsPhrase(text: string, phrase: string): boolean {
  const haystack = text.toLowerCase().normalize("NFC")
  let needle = phrase.toLowerCase().normalize("NFC").trim()
  if (fold(haystack) === haystack) needle = fold(needle)
  if (!needle) return false
  const escaped = needle.replace(/[.*+?^${}()|[\]\\]/g, "\\$&")
  return new RegExp(`(?<![\\p{L}\\d])${escaped}(?![\\p{L}\\d])`, "u").test(haystack)
}
