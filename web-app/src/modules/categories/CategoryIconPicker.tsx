"use client"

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

/** Bảng icon xếp theo nhóm. */
export function CategoryIconPicker({ id, icon, onPick }: { id: string; icon: string; onPick: (icon: string) => void }) {
  return (
    <div id={id} className="max-h-80 space-y-3 overflow-y-auto rounded-xl border p-3">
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
                onClick={() => onPick(name)}
                className={cn("grid place-items-center rounded-full p-0.5", name === icon && "ring-2 ring-primary")}
              >
                <CategoryIcon icon={name} className="size-12" />
              </button>
            ))}
          </div>
        </div>
      ))}
    </div>
  )
}
