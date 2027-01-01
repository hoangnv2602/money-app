"use client"

import { useState } from "react"
import { toast } from "sonner"
import { FormDialog, FormLayout } from "@/shared/components/FormDialog"
import { en, t } from "@/shared/lib/i18n"
import { Field, Select } from "@/shared/ui/field"
import { systemName } from "@/shared/utils/systemNames"
import { useMergeCategory, type Category } from "./categories.api"
import { useCategoryOptions } from "./useCategoryOptions"

/** `categories` là mọi danh mục của mình, gồm cả danh mục có sẵn. */
export function MergeDialog({ source, categories, onClose }: { source: Category; categories: Category[]; onClose: () => void }) {
  const merge = useMergeCategory(source.id)
  const toOptions = useCategoryOptions()
  const [targetId, setTargetId] = useState("")

  const hasChildren = categories.some((c) => c.parentCategoryId === source.id)
  const targets = categories.filter(
    (c) =>
      c.id !== source.id &&
      c.transactionType === source.transactionType &&
      c.isActive &&
      c.parentCategoryId !== source.id &&
      // Danh mục có con mà gộp vào một danh mục con thì thành ba cấp.
      (!hasChildren || !c.parentCategoryId),
  )
  const target = targets.find((c) => c.id === targetId)

  return (
    <FormDialog title={t(`Gộp danh mục ${source.name}`, en`Merge ${systemName(source.name)}`)} onClose={onClose}>
      <FormLayout
        error={merge.error}
        pending={merge.isPending}
        disabled={!target}
        submitLabel={t("Gộp", "Merge")}
        onSubmit={(event) => {
          event.preventDefault()
          merge.mutate(targetId, {
            onSuccess: () => {
              toast.success(t(`Đã gộp vào ${target?.name}.`, en`Merged into ${systemName(target?.name ?? "")}.`))
              onClose()
            },
          })
        }}
      >
        <Field label={t("Gộp vào", "Merge into")}>
          {(props) => (
            <Select {...props} autoFocus value={targetId} onChange={(event) => setTargetId(event.target.value)}>
              <option value="">{t("Chọn danh mục", "Choose a category")}</option>
              {toOptions(targets).map((option) => (
                <option key={option.id} value={option.id}>
                  {option.label}
                </option>
              ))}
            </Select>
          )}
        </Field>
        <p className="text-sm">
          {t(
            `Mọi giao dịch, giao dịch định kỳ, ngân sách và danh mục con của ${source.name} sẽ chuyển sang ${target?.name ?? "danh mục được chọn"}, rồi ${source.name} bị xoá. Ngân sách nào trùng kỳ với ngân sách của danh mục kia thì bị bỏ.`,
            en`All transactions, recurring transactions, budgets and subcategories in ${systemName(source.name)} will move to ${target ? systemName(target.name) : t("danh mục được chọn", "the chosen category")}, and ${systemName(source.name)} will be deleted. Budgets that overlap with the other category's budgets for the same period are removed.`,
          )}
        </p>
        <p className="text-sm font-medium text-expense">{t("Việc này không hoàn tác được.", "This can't be undone.")}</p>
      </FormLayout>
    </FormDialog>
  )
}
