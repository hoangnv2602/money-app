"use client"

import { Menu as Primitive } from "@base-ui/react/menu"
import { EllipsisVertical } from "lucide-react"
import type { ReactNode } from "react"
import { cn } from "@/shared/utils/cn"

export interface MenuOption {
  label: string
  icon: ReactNode
  danger?: boolean
  onSelect: () => void
}

/** Nút ba chấm dọc, như `OptionMenuButton` bên app. */
export const OptionMenu = ({ label, options, trigger = <EllipsisVertical className="size-5" /> }: { label: string; options: MenuOption[]; trigger?: ReactNode }) => (
  <Primitive.Root>
    <Primitive.Trigger aria-label={label} title={label} className="shrink-0 rounded-lg p-2 text-muted hover:bg-subtle">
      {trigger}
    </Primitive.Trigger>
    <Primitive.Portal>
      <Primitive.Positioner align="end" sideOffset={4} className="z-50 max-h-(--available-height)">
        <Primitive.Popup className="min-w-52 rounded-xl border bg-card p-1 shadow-xl max-h-(--available-height) overflow-y-auto outline-none">
          {options.map((option) => (
            <Primitive.Item
              key={option.label}
              onClick={option.onSelect}
              className={cn(
                "flex cursor-pointer items-center gap-3 rounded-lg px-3 py-2.5 text-sm outline-none data-highlighted:bg-subtle [&_svg]:size-4",
                option.danger && "text-expense",
              )}
            >
              {option.icon}
              {option.label}
            </Primitive.Item>
          ))}
        </Primitive.Popup>
      </Primitive.Positioner>
    </Primitive.Portal>
  </Primitive.Root>
)
