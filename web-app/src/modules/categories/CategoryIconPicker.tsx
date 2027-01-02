"use client"

import { t } from "@/shared/lib/i18n"
import { cn } from "@/shared/utils/cn"
import { systemName } from "@/shared/utils/systemNames"
import { CategoryIcon } from "./CategoryIcon"
import { categoryIconGroups, walletIcons } from "./categoryIconSet"

const groupNames: Record<string, string> = {
  wallet: t("Ví", "Wallet"),
  food: systemName("Ăn uống"),
  shopping: systemName("Mua sắm"),
  bills: systemName("Nhà cửa"),
  transport: systemName("Di chuyển"),
  health: systemName("Sức khoẻ"),
  family: t("Gia đình", "Family"),
  fun: systemName("Giải trí"),
  money: t("Tiền bạc", "Money"),
}

/** Bảng icon của danh mục hoặc ví, xếp theo nhóm. */
export function CategoryIconPicker({ id, icon, forWallet = false, onPick }: { id: string; icon: string; forWallet?: boolean; onPick: (icon: string) => void }) {
  const groups = Object.entries(categoryIconGroups).map(([group, names]) => [group, forWallet ? names.filter((name) => !walletIcons.includes(name)) : names] as const)
  return (
    <div id={id} className="max-h-80 space-y-3 overflow-y-auto rounded-xl border p-3">
      {(forWallet ? [["wallet", walletIcons] as const, ...groups] : groups).map(([group, names]) => (
        <div key={group}>
          <p className="mb-1.5 text-xs font-medium text-muted">{groupNames[group]}</p>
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
