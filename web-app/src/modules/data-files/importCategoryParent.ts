import type { Category, CategoryGroup } from "@/modules/categories"
import { containsPhrase } from "../../shared/utils/vietnamese.ts"

/** Bản sao của `ImportCategoryParent` bên app, sửa thì sửa cả hai. Cụm hẹp nghĩa đứng trước. */
const RULES: [parent: string, phrases: string[]][] = [
  ["Hoá đơn & Tiện ích", [
    "hoá đơn", "hóa đơn", "tiền điện", "tiền nước", "internet", "điện thoại", "bill", "bills", "electricity", "water", "phone", "utilities",
  ]],
  ["Nhà cửa", [
    "thuê nhà", "nhà cửa", "gia dụng", "sửa nhà", "tiền nhà", "rent", "rentals", "home maintenance", "houseware", "mortgage",
  ]],
  ["Di chuyển", [
    "xăng", "gửi xe", "taxi", "xe cộ", "mua xe", "bảo dưỡng xe", "sửa xe", "rửa xe", "petrol", "fuel", "parking", "parking fees", "vehicle maintenance", "car",
  ]],
  ["Sức khoẻ", [
    "thuốc", "khám", "bệnh viện", "nha khoa", "medicine", "pharmacy", "doctor", "medical check-up", "fitness",
  ]],
  ["Giáo dục", [
    "học phí", "học tập", "sách", "khoá học", "khóa học", "tuition", "books", "courses",
  ]],
  ["Ăn uống", [
    "ăn trưa", "ăn tối", "ăn vặt", "cà phê", "cafe", "nhà hàng", "lunch", "dinner", "coffee", "restaurants", "restaurant",
  ]],
  ["Mua sắm", [
    "quần áo", "phụ kiện", "giày dép", "đồ dùng cá nhân", "mua sắm", "làm đẹp", "mỹ phẩm", "clothing", "clothes", "footwear", "accessories", "personal items", "makeup",
  ]],
  ["Giải trí", [
    "phim", "phim ảnh", "du lịch", "trò chơi", "giải trí", "movies", "games", "travel", "streaming service",
  ]],
  ["Thu nhập khác", [
    "bán đồ", "được tặng", "thu lãi", "tiền lãi", "selling", "gifts", "interest", "collect interest",
  ]],
]

/** File chỉ ghi tên danh mục, không ghi cha con. Không chắc thì để ở cấp cao nhất. */
export function parentForImport(name: string, type: number, groups: CategoryGroup[]): Category | undefined {
  const parents = groups
    .flatMap((group) => group.categories)
    .filter((c) => c.isSystem && c.isActive && !c.parentCategoryId && c.transactionType === type)
  for (const [parent, phrases] of RULES) {
    if (!phrases.some((phrase) => containsPhrase(name, phrase))) continue
    const match = parents.find((c) => c.name === parent)
    if (match) return match
  }
  return undefined
}
