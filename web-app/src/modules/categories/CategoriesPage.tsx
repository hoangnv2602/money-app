"use client"

import { GitMerge, Pencil, Plus, WalletMinimal } from "lucide-react"
import { useState } from "react"
import { useUrlFilters } from "@/shared/components/MonthNav"
import { PageHeader } from "@/shared/components/PageHeader"
import { Card, Empty, QueryView } from "@/shared/components/states"
import { useSessionUser } from "@/shared/lib/session"
import { TransactionType } from "@/shared/lib/transactionType"
import { Button } from "@/shared/ui/button"
import { Select } from "@/shared/ui/field"
import { OptionMenu } from "@/shared/ui/menu"
import { cn } from "@/shared/utils/cn"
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

  const list = (items: Category[]) => (
    <ul className="grid gap-x-8 gap-y-1 sm:grid-cols-2 xl:grid-cols-3">
      {toOptions(items)
        .map(({ id }) => items.find((c) => c.id === id)!)
        .map((c) => (
          <li key={c.id} className={cn("flex min-w-0 items-center gap-3 py-2", !c.isActive && "opacity-60")}>
            <CategoryIcon icon={c.icon} color={c.color} />
            <span className="min-w-0 flex-1">
              <span className="block truncate text-sm font-medium">{c.name}</span>
              <span className="block truncate text-xs text-muted">
                {c.isActive ? (c.parentCategoryName ?? c.categoryGroupName) : "Đang ẩn"}
              </span>
            </span>
            <OptionMenu
              label={`Tuỳ chọn cho danh mục ${c.name}`}
              options={[
                ...(c.isSystem ? [] : [{ label: "Sửa danh mục", icon: <Pencil />, onSelect: () => setEditing({ category: c }) }]),
                { label: "Chọn ví dùng danh mục này", icon: <WalletMinimal />, onSelect: () => setTarget({ category: c, action: "wallets" }) },
                ...(c.isSystem
                  ? []
                  : [{ label: "Gộp vào danh mục khác", icon: <GitMerge />, onSelect: () => setTarget({ category: c, action: "merge" }) }]),
              ]}
            />
          </li>
        ))}
    </ul>
  )

  return (
    <>
      <PageHeader title="Danh mục">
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
          aria-label="Sắp xếp danh mục"
          className="w-auto"
          value={byUse ? "use" : "name"}
          onChange={(event) => setCategorySort(event.target.value === "use")}
        >
          <option value="name">Xếp theo tên</option>
          <option value="use">Hay dùng trước</option>
        </Select>
        <Button className="h-11" onClick={() => setEditing({})}>
          <Plus /> Thêm danh mục
        </Button>
      </PageHeader>
      <QueryView query={query} rows={8}>
        {() => {
          const ofType = mine.filter((c) => c.transactionType === type)
          const own = ofType.filter((c) => !c.isSystem)
          return (
            <div className="flex flex-col gap-6">
              <section className="flex flex-col gap-2.5">
                <h2 className="text-xs font-bold tracking-wide text-muted uppercase">Danh mục của tôi</h2>
                <Card className="py-3">{own.length > 0 ? list(own) : <Empty>Bạn chưa tự tạo danh mục nào.</Empty>}</Card>
              </section>
              <section className="flex flex-col gap-2.5">
                <h2 className="text-xs font-bold tracking-wide text-muted uppercase">Danh mục có sẵn</h2>
                <Card className="py-3">{list(ofType.filter((c) => c.isSystem && c.isActive))}</Card>
              </section>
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
