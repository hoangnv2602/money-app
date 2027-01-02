import { cn } from "@/shared/utils/cn"
import { artOf, categoryLook } from "./categoryLook"

/** `name` để đoán hình cho danh mục chưa có hình riêng. */
export function CategoryIcon({
  icon,
  name,
  color,
  className,
}: {
  icon?: string | null
  name?: string | null
  color?: string | null
  className?: string
}) {
  const look = categoryLook(name, icon, color)
  return (
    <svg aria-hidden viewBox="0 0 24 24" className={cn("size-10 shrink-0", className)} fill="none" strokeLinecap="round" strokeLinejoin="round">
      <circle cx={12} cy={12} r={12} fill={look.color} />
      {artOf(look.icon).layers.map((layer, i) =>
        layer.width ? <path key={i} d={layer.d} stroke={layer.color} strokeWidth={layer.width} /> : <path key={i} d={layer.d} fill={layer.color} />,
      )}
    </svg>
  )
}
