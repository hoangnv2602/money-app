import { cn } from "@/shared/utils"
import { navIcons } from "../categoryIconSet"

export type NavIconName = keyof typeof navIcons

/** Hình của menu chính, lấy màu chữ xung quanh. */
export const NavIcon = ({ name, className }: { name: NavIconName; className?: string }) => (
  <svg aria-hidden viewBox="0 0 24 24" className={cn("size-5.5! shrink-0", className)} fill="none" strokeLinecap="round" strokeLinejoin="round">
    {navIcons[name].map(({ soft, width, d }, i) => (
      <path key={i} d={d} opacity={soft ? 0.38 : undefined} {...(width ? { stroke: "currentColor", strokeWidth: width } : { fill: "currentColor" })} />
    ))}
  </svg>
)
