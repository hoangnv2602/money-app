import {
  ArrowDownLeft, ArrowLeft, ArrowRight, ArrowUpRight, Baby, Banknote, BookOpen, Briefcase, Car,
  Clapperboard, Coffee, Dumbbell, Flower2, Fuel, Gamepad2, Gift, GraduationCap, Handshake, HeartHandshake,
  House, PartyPopper, PawPrint, PiggyBank, Plane, ReceiptText, Shapes, Shirt, ShoppingBag, ShoppingCart,
  Smartphone, Star, Stethoscope, TrendingUp, Utensils, Wifi, type LucideIcon,
} from "lucide-react"
import { cn } from "@/shared/utils/cn"

/** Cùng bộ tên icon với `category_icons.dart` bên app. Thêm tên mới thì thêm ở cả hai nơi. */
const icons: Record<string, LucideIcon> = {
  school: GraduationCap, shopping_bag: ShoppingBag, receipt: ReceiptText, receipt_long: ReceiptText,
  restaurant: Utensils, directions_car: Car, sports_esports: Gamepad2, medical_services: Stethoscope,
  local_hospital: Stethoscope, home: House, house: House, work: Briefcase, card_giftcard: Gift,
  trending_up: TrendingUp, borrow: ArrowRight, lend: ArrowLeft, repay: ArrowUpRight, collect: ArrowDownLeft,
  coffee: Coffee, free_breakfast: Coffee, shopping_cart: ShoppingCart, handshake: Handshake, star: Star,
  movie: Clapperboard, child_care: Baby, payments: Banknote, pets: PawPrint, fitness_center: Dumbbell,
  flight: Plane, savings: PiggyBank, smartphone: Smartphone, wifi: Wifi, local_gas_station: Fuel,
  checkroom: Shirt, spa: Flower2, menu_book: BookOpen, celebration: PartyPopper,
  volunteer_activism: HeartHandshake,
}

/** Icon chọn được khi tự tạo danh mục, khớp `pickableCategoryIcons` bên app. */
export const PICKABLE_ICONS = [
  "star", "restaurant", "coffee", "shopping_bag", "checkroom", "home", "receipt", "wifi", "smartphone", "directions_car",
  "local_gas_station", "flight", "medical_services", "fitness_center", "spa", "school", "menu_book", "movie", "sports_esports",
  "child_care", "pets", "card_giftcard", "celebration", "volunteer_activism", "work", "payments", "trending_up", "savings", "handshake",
]

export function CategoryIcon({
  icon,
  color,
  className,
}: {
  icon?: string | null
  color?: string | null
  className?: string
}) {
  const Icon = icons[icon ?? ""] ?? Shapes
  const tint = color || "var(--primary)"
  return (
    <span
      aria-hidden
      className={cn("grid size-10 shrink-0 place-items-center rounded-xl", className)}
      style={{ color: tint, backgroundColor: `color-mix(in srgb, ${tint} 14%, transparent)` }}
    >
      <Icon className="size-5" />
    </span>
  )
}
