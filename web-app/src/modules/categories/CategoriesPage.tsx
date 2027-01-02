"use client"

import { GitMerge, Pencil, Plus, WalletMinimal } from "lucide-react"
import { useState } from "react"
import { useUrlFilters } from "@/shared/components/MonthNav"
import { PageHeader } from "@/shared/components/PageHeader"
import { Card, QueryView } from "@/shared/components/states"
import { en, t } from "@/shared/lib/i18n"
import { useSessionUser } from "@/shared/lib/session"
import { TransactionType } from "@/shared/lib/transactionType"
import { Button } from "@/shared/ui/button"
import { Select } from "@/shared/ui/field"
import { OptionMenu } from "@/shared/ui/menu"
import { cn } from "@/shared/utils/cn"
import { systemName } from "@/shared/utils/systemNames"
import { CategoryDialog, CATEGORY_TYPES } from "./CategoryDialog"
import { CategoryIcon } from "./CategoryIcon"
import { CategoryWalletsDialog } from "./CategoryWalletsDialog"
import { useCategories, type Category } from "./categories.api"
import { MergeDialog } from "./MergeDialog"
import { setCategorySort, useCategoryOptions, useSortByUse } from "./useCategoryOptions"

export function CategoriesPage() {
  const { params, set } = useUrlFilters()
  const type = params.get("type") === "income" ? TransactionType.Income : TransactionType.Expense
  const query = useCategories()
  const user = useSessionUser()
  const [editing, setEditing] = useState<{ category?: Category } | null>(null)
  const [target, setTarget] = useState<{ category: Category; action: "merge" | "wallets" } | null>(null)
  const byUse = useSortByUse()
  const toOptions = useCategoryOptions()

  // API trả cả danh mục riêng của người chia sẻ ví cho mình; ở đây chỉ quản lý của mình.
  const mine = (query.data ?? []).filter((c) => c.isSystem || c.customerId === user?.id)

  const sorted = (items: Category[]) => toOptions(items).map(({ id }) => items.find((c) => c.id === id)!)

  const row = (c: Category, note?: string) => (
    <div className={cn("flex min-w-0 items-center gap-3", !c.isActive && "opacity-60")}>
      <CategoryIcon icon={c.icon} name={c.name} color={c.color} className={c.parentCategoryId ? "size-9" : "size-11"} />
      <span className="min-w-0 flex-1">
        <span className={cn("block truncate text-sm", c.parentCategoryId ? "font-medium" : "font-bold")}>{systemName(c.name)}</span>
        {note && <span className="block truncate text-xs text-muted">{note}</span>}
      </span>
      <OptionMenu
        label={t(`Tuỳ chọn cho danh mục ${c.name}`, en`Options for ${systemName(c.name)}`)}
        options={[
          ...(c.isSystem ? [] : [{ label: t("Sửa danh mục", "Edit category"), icon: <Pencil />, onSelect: () => setEditing({ category: c }) }]),
          { label: t("Chọn ví dùng danh mục này", "Choose wallets that use this category"), icon: <WalletMinimal />, onSelect: () => setTarget({ category: c, action: "wallets" }) },
          ...(c.isSystem
            ? []
            : [{ label: t("Gộp vào danh mục khác", "Merge into another category"), icon: <GitMerge />, onSelect: () => setTarget({ category: c, action: "merge" }) }]),
        ]}
      />
    </div>
  )
  const noteOf = (c: Category) => (!c.isActive ? t("Đang ẩn", "Hidden") : c.isSystem ? t("Có sẵn", "Built-in") : undefined)

  return (
    <>
      <PageHeader title={t("Danh mục", "Categories")}>
        <div className="flex gap-1 rounded-xl bg-subtle p-1">
          {CATEGORY_TYPES.map((item) => (
            <button
              key={item.value}
              type="button"
              aria-pressed={Number(item.value) === type}
              onClick={() => set({ type: Number(item.value) === TransactionType.Income ? "income" : null })}
              className={cn("rounded-lg px-3 py-2 text-sm font-medium", Number(item.value) === type ? "bg-primary text-white" : "text-muted")}
            >
              {item.label}
            </button>
          ))}
        </div>
        <Select
          aria-label={t("Sắp xếp danh mục", "Sort categories")}
          className="w-auto"
          value={byUse ? "use" : "name"}
          onChange={(event) => setCategorySort(event.target.value === "use")}
        >
          <option value="name">{t("Xếp theo tên", "By name")}</option>
          <option value="use">{t("Hay dùng trước", "Most used first")}</option>
        </Select>
        <Button className="h-11" onClick={() => setEditing({})}>
          <Plus /> {t("Thêm danh mục", "Add category")}
        </Button>
      </PageHeader>
      <QueryView query={query} rows={8}>
        {() => {
          const ofType = mine.filter((c) => c.transactionType === type && (c.isActive || !c.isSystem))
          const ids = new Set(ofType.map((c) => c.id))
          const childrenOf = (id: string) => sorted(ofType.filter((c) => c.parentCategoryId === id))
          return (
            <div className="columns-1 gap-4 md:columns-2 xl:columns-3">
              {sorted(ofType.filter((c) => !c.parentCategoryId || !ids.has(c.parentCategoryId))).map((parent) => {
                const children = childrenOf(parent.id)
                return (
                  <Card key={parent.id} className="mb-4 break-inside-avoid p-4">
                    {row(parent, noteOf(parent))}
                    {children.length > 0 && (
                      <ul className="ms-5.5 mt-1">
                        {children.map((child) => (
                          // Nhánh nối từ cha xuống: dòng cuối chỉ kẻ tới giữa dòng.
                          <li key={child.id} className="relative py-1.5 ps-7 before:absolute before:start-0 before:top-0 before:h-full before:border-s before:border-border after:border-border after:absolute after:start-0 after:top-1/2 after:w-5 after:border-t last:before:h-1/2">
                            {row(child, child.isActive ? undefined : noteOf(child))}
                          </li>
                        ))}
                      </ul>
                    )}
                  </Card>
                )
              })}
            </div>
          )
        }}
      </QueryView>
      {editing && <CategoryDialog existing={editing.category} initialType={type} categories={mine} onClose={() => setEditing(null)} />}
      {target?.action === "merge" && <MergeDialog source={target.category} categories={mine} onClose={() => setTarget(null)} />}
      {target?.action === "wallets" && <CategoryWalletsDialog category={target.category} categories={mine} onClose={() => setTarget(null)} />}
    </>
  )
}
