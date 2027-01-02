import { cn } from "@/shared/utils/cn"
import { artOf } from "./categoryLook"
import { appIcons } from "./categoryIconSet"

export type AppIconName = keyof typeof appIcons

/** Hình của một tính năng, cùng bộ với hình danh mục và với app. Nút bấm và thanh bên vẫn dùng icon nét đơn của lucide. */
export const AppIcon = ({ name, color, className }: { name: AppIconName; color?: string; className?: string }) => (
  <IconArt art={appIcons[name]} color={color} className={className} />
)

export function IconArt({ art, color, className }: { art: string; color?: string; className?: string }) {
  const { color: own, layers } = artOf(art) ?? artOf("category")
  return (
    <svg aria-hidden viewBox="0 0 24 24" className={cn("size-10 shrink-0", className)} fill="none" strokeLinecap="round" strokeLinejoin="round">
      <circle cx={12} cy={12} r={12} fill={color ?? own} />
      {layers.map((layer, i) =>
        layer.width ? <path key={i} d={layer.d} stroke={layer.color} strokeWidth={layer.width} /> : <path key={i} d={layer.d} fill={layer.color} />,
      )}
    </svg>
  )
}
