"use client"

import { ChevronDown } from "lucide-react"
import Link from "next/link"
import { useState } from "react"
import { CategoryIcon, categoryLook } from "@/modules/categories"
import { Empty, ProgressBar } from "@/shared/components/states"
import { en, t } from "@/shared/lib/i18n"
import { cn } from "@/shared/utils/cn"
import { formatMoney } from "@/shared/utils/money"
import { systemName } from "@/shared/utils/systemNames"
import type { ReportCategory } from "./reports.api"

const Share = ({ item, currency }: { item: ReportCategory; currency: string }) => (
  <span className="min-w-24 text-end">
    <span className="block text-sm font-bold">{formatMoney(item.amount, currency)}</span>
    <span className="block text-xs text-muted">{Math.round(item.percent)}%</span>
  </span>
)

/** Bấm tên để xem riêng danh mục, bấm mũi tên để xem các danh mục con. */
function Row({ item, currency, hrefOf }: { item: ReportCategory; currency: string; hrefOf: (categoryId: string) => string }) {
  const [open, setOpen] = useState(false)
  const body = (
    <>
      <CategoryIcon icon={item.icon} name={item.name} color={item.color} />
      <span className="flex min-w-0 flex-1 flex-col gap-1.5">
        <span className="truncate text-sm font-medium">{systemName(item.name)}</span>
        <ProgressBar percent={item.percent} color={categoryLook(item.name, item.icon, item.color).color} label={t(`Tỉ lệ của ${item.name}`, en`${systemName(item.name)} share`)} />
      </span>
      <Share item={item} currency={currency} />
    </>
  )
  const line = "flex min-w-0 flex-1 items-center gap-3 rounded-xl p-2"

  return (
    <li>
      <div className="flex items-center">
        {item.categoryId ? (
          <Link href={hrefOf(item.categoryId)} className={cn(line, "hover:bg-subtle")}>
            {body}
          </Link>
        ) : (
          <div className={line}>{body}</div>
        )}
        {item.children.length > 0 ? (
          <button
            type="button"
            aria-expanded={open}
            aria-label={t(`Danh mục con của ${item.name}`, en`Subcategories of ${systemName(item.name)}`)}
            onClick={() => setOpen(!open)}
            className="rounded-lg p-2 text-muted hover:bg-subtle"
          >
            <ChevronDown className={cn("size-4 transition", open && "rotate-180")} />
          </button>
        ) : (
          <span className="w-8 shrink-0" />
        )}
      </div>
      {open && (
        <ul className="mb-2 ms-14 flex flex-col gap-2 border-s ps-3">
          {item.children.map((child) => (
            <li key={child.categoryId} className="flex items-center gap-3 pe-10">
              <CategoryIcon icon={child.icon} name={child.name} color={child.color} className="size-8" />
              <span className="min-w-0 flex-1 truncate text-sm">
                {systemName(child.name)}
                {child.categoryId === item.categoryId && <span className="text-muted"> {t("(ghi thẳng)", "(directly)")}</span>}
              </span>
              <Share item={child} currency={currency} />
            </li>
          ))}
        </ul>
      )}
    </li>
  )
}

export const Breakdown = ({
  items,
  currency,
  empty,
  hrefOf,
}: {
  items: ReportCategory[]
  currency: string
  empty: string
  hrefOf: (categoryId: string) => string
}) =>
  items.length === 0 ? (
    <Empty>{empty}</Empty>
  ) : (
    <ul className="flex flex-col gap-1">
      {items.map((item) => (
        <Row key={item.categoryId ?? "none"} item={item} currency={currency} hrefOf={hrefOf} />
      ))}
    </ul>
  )
