import { IconArt } from "./AppIcon"
import { categoryLook } from "./categoryLook"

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
  return <IconArt art={look.icon} color={look.color} className={className} />
}
