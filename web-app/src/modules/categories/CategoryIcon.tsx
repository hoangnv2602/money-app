import { cn } from "@/shared/utils/cn"
import { categoryIconAliases, categoryIconArt } from "./categoryIconSet"

const artOf = (icon: string) => categoryIconArt[categoryIconAliases[icon] ?? icon]

/** Màu đi theo icon, người dùng không chọn riêng. */
export const iconColor = (icon: string) => (artOf(icon) ?? categoryIconArt.category).color

/** `color` là màu đã lưu, chỉ dùng cho danh mục chưa có hình riêng. */
export function CategoryIcon({
  icon,
  color,
  className,
}: {
  icon?: string | null
  color?: string | null
  className?: string
}) {
  const known = icon && icon !== "category" ? artOf(icon) : undefined
  const art = known ?? categoryIconArt.category
  return (
    <svg aria-hidden viewBox="0 0 24 24" className={cn("size-10 shrink-0", className)} fill="none" strokeLinecap="round" strokeLinejoin="round">
      <circle cx={12} cy={12} r={12} fill={known ? art.color : color || art.color} />
      {art.layers.map((layer, i) =>
        layer.width ? <path key={i} d={layer.d} stroke={layer.color} strokeWidth={layer.width} /> : <path key={i} d={layer.d} fill={layer.color} />,
      )}
    </svg>
  )
}
