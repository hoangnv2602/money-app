"use client"

import { ChevronDown } from "lucide-react"
import { useId, useState } from "react"
import { t } from "@/shared/lib/i18n"
import { cn } from "@/shared/utils/cn"
import { systemName } from "@/shared/utils/systemNames"
import { CategoryIcon } from "./CategoryIcon"
import { categoryIconGroups } from "./categoryIconSet"

const groupNames: Record<keyof typeof categoryIconGroups, string> = {
  food: systemName("Ăn uống"),
  shopping: systemName("Mua sắm"),
  bills: systemName("Nhà cửa"),
  transport: systemName("Di chuyển"),
  health: systemName("Sức khoẻ"),
  family: t("Gia đình", "Family"),
  fun: systemName("Giải trí"),
  money: t("Tiền bạc", "Money"),
}

/** Ô chọn icon: bấm vào mới mở bảng icon xếp theo nhóm. */
export function CategoryIconPicker({ icon, color, onPick }: { icon: string; color: string; onPick: (icon: string) => void }) {
  const [open, setOpen] = useState(false)
  const panelId = useId()

  return (
    <div>
      <p className="mb-1.5 text-xs text-muted">{t("Biểu tượng", "Icon")}</p>
      <button
        type="button"
        aria-expanded={open}
        aria-controls={panelId}
        onClick={() => setOpen(!open)}
        className="flex w-full items-center gap-3 rounded-xl border bg-card p-2 text-start text-sm"
      >
        <CategoryIcon icon={icon} color={color} />
        <span className="flex-1">{t("Chọn biểu tượng", "Choose an icon")}</span>
        <ChevronDown aria-hidden className={cn("size-4 text-muted transition-transform", open && "rotate-180")} />
      </button>
      {open && (
        <div id={panelId} className="mt-2 max-h-80 space-y-3 overflow-y-auto rounded-xl border p-3">
          {Object.entries(categoryIconGroups).map(([group, names]) => (
            <div key={group}>
              <p className="mb-1.5 text-xs font-medium text-muted">{groupNames[group as keyof typeof categoryIconGroups]}</p>
              <div className="grid grid-cols-[repeat(auto-fill,minmax(3.25rem,1fr))] gap-1.5">
                {names.map((name) => (
                  <button
                    key={name}
                    type="button"
                    aria-label={name.replaceAll("_", " ")}
                    aria-pressed={name === icon}
                    onClick={() => {
                      onPick(name)
                      setOpen(false)
                    }}
                    className={cn("grid place-items-center rounded-full p-0.5", name === icon && "ring-2 ring-primary")}
                  >
                    <CategoryIcon icon={name} className="size-12" />
                  </button>
                ))}
              </div>
            </div>
          ))}
        </div>
      )}
    </div>
  )
}
