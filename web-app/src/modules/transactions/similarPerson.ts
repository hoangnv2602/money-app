import { fold } from "../../shared/utils/vietnamese.ts"

/** Những tiếng viết bằng chữ Latin mà tên người đổi đuôi theo câu. Chữ Nga, Hy Lạp thì nhận ra ngay từ mặt chữ. */
const INFLECTED = ["pl", "cs", "sk", "sr", "hu", "tr"]
const VOWELS = /[aeiouyаеиоуыэюяьъієαεηιουω]/gu
const ENDING = /^(?:ovi|owi|em|om|ie|ye|ya|den|dan|nak|nek|tol|ом|ем|им|ой|еи|ови|еви)$/u

const keyOf = (name: string) => name.trim().toLowerCase().replace(/\s+/g, " ")

/** Số chữ khác nhau ở đuôi, null là hai từ không liên quan: "Анне" và "Анна" khác 1 chữ mỗi bên. */
function endingGap(a: string, b: string): number | null {
  const [left, right] = [a, b].map((word) => word.replace(/[ςσ]$/u, ""))
  let same = 0
  while (same < left.length && left[same] === right[same]) same++
  const tails = [left.slice(same), right.slice(same)]
  const gap = tails[0].length + tails[1].length
  if (gap === 0) return 0
  if (same < 2) return null
  if (tails.some((tail, index) => tail === "" && ENDING.test(tails[1 - index]))) return gap
  // "Павел" – "Павлу", "Marek" – "Markowi": nguyên âm giữa từ rụng đi khi đổi đuôi.
  const bones = (word: string) => word.replace(/(?<=.{3})(?:owi|ovi|ови|еви)$/u, "").replace(VOWELS, "")
  const isShort = tails.every((tail) => tail.length <= 2) || [left, right].some((word) => /(?:owi|ovi|ови|еви)$/u.test(word))
  return isShort && bones(left) === bones(right) ? gap : null
}

/**
 * Người đã có trong sổ nợ mà tên vừa gõ có lẽ đang nói tới. Sổ nợ gộp theo tên, lệch một chữ là tách thành hai người.
 * Chỉ để gợi ý: "Hoa" và "Hoà" vẫn có thể là hai người. Bản sao của `similarPerson` bên app.
 */
export function similarPerson(typed: string, names: string[], language: string): string | null {
  const key = keyOf(typed)
  if (!key || names.some((name) => keyOf(name) === key)) return null
  const plain = fold(key)
  const inflected = INFLECTED.includes(language) || /[\u0370-\u03ff\u0400-\u04ff]/.test(key)

  let best: string | null = null
  let bestGap = Infinity
  for (const name of names) {
    const other = keyOf(name)
    const otherPlain = fold(other)
    let gap: number | null = null
    // Một bên gõ không dấu. Cả hai đều có dấu mà khác nhau ("Hưng", "Hùng") thì là hai tên.
    if (plain === otherPlain && (plain === key || otherPlain === other)) gap = 0
    else if (inflected) {
      const [words, others] = [plain.split(" "), otherPlain.split(" ")]
      const gaps = words.length === others.length ? words.map((word, index) => endingGap(word, others[index])) : [null]
      gap = gaps.reduce((sum, item) => (sum === null || item === null ? null : sum + item), 0)
    }
    if (gap !== null && gap < bestGap) [best, bestGap] = [name, gap]
  }
  return best
}
