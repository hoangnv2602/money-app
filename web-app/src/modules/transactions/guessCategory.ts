import type { Category } from "@/modules/categories"
import type { Transaction } from "./transactions.api"
import { language as currentLanguage } from "../../shared/lib/i18n.ts"
import { containsPhrase, fold, wordsOf } from "../../shared/utils/vietnamese.ts"
import { ENGLISH_NAMES, systemName } from "../../shared/utils/systemNames.ts"
import { keywordsIn } from "./quickEntry.ts"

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
  // Danh mục con lặp lại từ của danh mục cha: dài bằng nhau thì con thắng.
  "Cà phê": ["cafe", "coffee"],
  "Hoá đơn điện": ["điện", "tiền điện"],
  "Hoá đơn nước": ["tiền nước"],
  "Hoá đơn điện thoại": ["nạp điện thoại", "cước điện thoại"],
  "Hoá đơn internet": ["internet", "wifi"],
  "Hoá đơn gas": ["gas"],
  "Hoá đơn TV": ["truyền hình"],
  "Thuê nhà": ["tiền nhà", "tiền trọ", "phòng trọ"],
  "Xăng dầu": ["xăng"],
  "Gửi xe": ["giữ xe"],
  "Bảo dưỡng xe": ["rửa xe", "sửa xe", "thay nhớt"],
  Taxi: ["grab", "xe ôm"],
  "Quần áo": ["quần", "áo"],
  "Giày dép": ["giày", "dép"],
  "Làm đẹp": ["mỹ phẩm", "son"],
  "Khám chữa bệnh": ["khám", "khám bệnh", "bệnh viện", "nha khoa", "viện phí"],
  "Thể thao": ["gym"],
  "Phim ảnh": ["phim", "xem phim"],
  "Trò chơi": ["game"],
  "Du lịch": ["khách sạn"],
  "Tiệc tùng": ["nhậu", "bia"],
  "Học phí": ["học thêm", "khoá học", "khóa học"],
  "Sửa chữa nhà cửa": ["sửa nhà"],
  "Vật nuôi": ["thú cưng", "thức ăn cho mèo", "thức ăn cho chó"],
  "Cưới hỏi": ["đám cưới", "mừng cưới"],
  "Tang lễ": ["đám tang", "phúng điếu"],
  "Thu lãi": ["tiền lãi"],
  "Được tặng": ["lì xì"],
}

const ENGLISH_KEYWORDS: Record<string, string[]> = {
  "Ăn sáng": [
    "breakfast", "bagel", "cereal",
  ],
  "Ăn uống": [
    "food", "lunch", "dinner", "tea", "restaurant", "beer", "drinks", "snack", "snacks", "burger", "sushi", "takeaway",
    "takeout", "starbucks", "mcdonalds",
  ],
  "Đi chợ": [
    "groceries", "grocery", "supermarket", "vegetables", "fruit", "milk", "eggs", "walmart", "costco", "tesco", "aldi", "lidl",
  ],
  "Di chuyển": [
    "petrol", "fuel", "gas station", "uber", "lyft", "bus", "train", "subway", "metro", "parking", "flight", "flights", "toll",
    "car wash",
  ],
  "Mua sắm": [
    "clothes", "shoes", "shirt", "dress", "makeup", "amazon", "ebay", "ikea",
  ],
  "Hoá đơn & Tiện ích": [
    "bill", "bills", "electricity", "electric bill", "water bill", "phone bill", "gas bill", "utilities",
  ],
  "Nhà cửa": [
    "rent", "mortgage", "furniture",
  ],
  "Sức khoẻ": [
    "medicine", "pharmacy", "doctor", "dentist", "hospital",
  ],
  "Giải trí": [
    "movie", "movies", "cinema", "concert", "games", "hotel", "vacation", "holiday", "travel",
  ],
  "Giáo dục": [
    "tuition", "book", "books", "course", "school",
  ],
  "Con cái": [
    "diapers", "nappies", "toys", "daycare", "babysitter",
  ],
  "Đầu tư": [
    "stocks", "shares", "crypto", "bonds",
  ],
  Lương: [
    "paycheck", "payday", "wages",
  ],
  "Thu nhập khác": [
    "refund", "cashback", "interest",
  ],
  // Danh mục con lặp lại từ của danh mục cha: dài bằng nhau thì con thắng.
  "Nhà hàng": ["restaurant"],
  "Cà phê": ["starbucks"],
  "Hoá đơn điện": ["electricity", "electric bill"],
  "Thuê nhà": ["rent"],
  "Xăng dầu": ["petrol", "gas station"],
  "Bảo dưỡng xe": ["car wash"],
  Taxi: ["uber", "lyft"],
  "Quần áo": ["clothes", "shirt", "dress"],
  "Giày dép": ["shoes"],
  "Làm đẹp": ["makeup"],
  "Khám chữa bệnh": ["doctor", "dentist", "hospital"],
  Thuốc: ["pharmacy"],
  "Thể thao": ["gym"],
  "Phim ảnh": ["movie", "cinema"],
  "Trò chơi": ["game"],
  "Du lịch": ["hotel", "vacation", "holiday", "flight", "flights"],
  "Tiệc tùng": ["beer"],
  Sách: ["book"],
  "Học phí": ["course"],
  "Vật nuôi": ["vet", "pet food"],
  "Cưới hỏi": ["wedding"],
  "Tang lễ": ["funeral"],
  "Thu lãi": ["interest"],
}

const keywordsOf = (name: string, language: string) => {
  const local = keywordsIn(language, name)
  return [
    systemName(name),
    // Từ tiếng Việt bỏ dấu ra "an", "ta", "ca": người Đức, người Tây Ban Nha gõ câu nào cũng trúng.
    ...(local ?? KEYWORDS[name] ?? []),
    ENGLISH_NAMES[name] ?? name,
    ...(ENGLISH_KEYWORDS[name] ?? []),
  ]
}

const rank = (category: Category) => (!category.isSystem ? 2 : category.parentCategoryId ? 1 : 0)

/** Chuẩn bị một lần cho cả file: dò lại nghìn khoản cũ cho từng dòng thì trình duyệt đứng hình. */
export function categoryGuesser(categories: Category[], history: Transaction[], language = currentLanguage) {
  const ignoreAccents = keywordsIn(language, "") !== null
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

    // Cụm dài hơn nói rõ hơn: "tiền nước" thắng "nước", "đi chợ" thắng "ăn". Dài bằng nhau thì danh mục người dùng
    // tự tạo thắng, rồi tới danh mục con: đã có "Cà phê" là không muốn cà phê rơi vào "Ăn uống".
    let best: Category | null = null
    let bestLength = 0
    for (const category of active.values()) {
      for (const phrase of [category.name, ...(category.isSystem ? keywordsOf(category.name, language) : [])]) {
        const better = phrase.length > bestLength || (phrase.length === bestLength && best && rank(category) > rank(best))
        if (better && containsPhrase(note, phrase, ignoreAccents)) {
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
