import type { Category } from "@/modules/categories"
import type { Transaction } from "@/modules/transactions"
import { containsPhrase, fold, wordsOf } from "../../shared/utils/vietnamese.ts"

/** Bản sao của `CategoryGuesser._keywords` bên app: tra theo tên danh mục có sẵn, đổi tên bên `api/` thì đổi cả hai. */
const KEYWORDS: Record<string, string[]> = {
  "Ăn sáng": ["phở", "bún", "xôi", "bánh mì", "hủ tiếu", "bánh cuốn"],
  "Ăn uống": [
    "ăn", "cơm", "cà phê", "cafe", "coffee", "trà", "trà sữa", "trà đá", "nước ngọt", "nước mía", "sinh tố", "bia", "nhậu", "lẩu",
    "nướng", "pizza", "gà rán", "chè", "kem",
  ],
  "Đi chợ": ["chợ", "siêu thị", "rau", "thịt", "cá", "trứng", "gạo", "trái cây", "winmart"],
  "Di chuyển": [
    "xăng", "grab", "taxi", "xe ôm", "gửi xe", "giữ xe", "rửa xe", "sửa xe", "vé xe", "xe buýt", "vé máy bay", "vé tàu", "phí cầu đường",
  ],
  "Mua sắm": ["quần", "áo", "giày", "dép", "túi", "mỹ phẩm", "son", "shopee", "lazada", "tiki"],
  "Hoá đơn & Tiện ích": [
    "điện", "tiền điện", "tiền nước", "điện nước", "internet", "wifi", "gas", "truyền hình", "nạp điện thoại", "cước điện thoại",
    "netflix", "youtube", "spotify",
  ],
  "Nhà cửa": ["tiền nhà", "thuê nhà", "tiền trọ", "phòng trọ", "chung cư", "sửa nhà"],
  "Sức khoẻ": ["thuốc", "khám", "khám bệnh", "bệnh viện", "nha khoa", "gym", "viện phí"],
  "Giải trí": ["phim", "xem phim", "karaoke", "game", "du lịch", "khách sạn"],
  "Giáo dục": ["học phí", "sách", "khoá học", "khóa học", "học thêm"],
  "Con cái": ["bỉm", "tã", "sữa bột", "đồ chơi", "cho con"],
  "Đầu tư": ["cổ phiếu", "chứng khoán", "chứng chỉ quỹ", "mua vàng"],
  Lương: ["nhận lương", "lĩnh lương"],
  "Thu nhập khác": ["lì xì", "hoàn tiền", "tiền lãi", "bán đồ", "được tặng"],
}

/** Chuẩn bị một lần cho cả file: dò lại nghìn khoản cũ cho từng dòng thì trình duyệt đứng hình. */
export function categoryGuesser(categories: Category[], history: Transaction[]) {
  const active = new Map(categories.filter((c) => c.isActive).map((c) => [c.id, c]))
  const byNote = new Map<string, Category>()
  for (const tx of [...history].sort((a, b) => b.transactionDate.localeCompare(a.transactionDate))) {
    const category = active.get(tx.categoryId ?? "")
    const note = fold(tx.note?.trim() ?? "")
    if (category && note && !byNote.has(note)) byNote.set(note, category)
  }
  const past = [...byNote].map(([note, category]) => ({ words: wordsOf(note), category }))
  const known = new Map<string, Category | null>()

  const search = (note: string): Category | null => {
    // Đã từng ghi y hệt thì theo đúng cách người dùng xếp lần đó, kể cả khi khác từ khoá.
    const same = byNote.get(fold(note))
    if (same) return same

    // Cụm dài hơn nói rõ hơn: "tiền nước" thắng "nước", "đi chợ" thắng "ăn".
    let best: Category | null = null
    let bestLength = 0
    for (const category of active.values()) {
      for (const phrase of [category.name, ...((category.isSystem && KEYWORDS[category.name]) || [])]) {
        if (phrase.length > bestLength && containsPhrase(note, phrase)) {
          best = category
          bestLength = phrase.length
        }
      }
    }
    if (best) return best

    // Gần giống một câu cũ: trùng quá nửa số từ của cả hai câu.
    const words = wordsOf(note)
    let bestScore = 0.5
    for (const item of past) {
      const common = [...words].filter((word) => item.words.has(word)).length
      const score = common / (words.size + item.words.size - common)
      if (score > bestScore) {
        bestScore = score
        best = item.category
      }
    }
    return best
  }

  return (text: string): Category | null => {
    const note = text.trim()
    if (!note) return null
    if (!known.has(note)) known.set(note, search(note))
    return known.get(note) ?? null
  }
}
