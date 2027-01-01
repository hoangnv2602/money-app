"use client"

import { useState } from "react"
import { toast } from "sonner"
import { FormDialog, FormLayout } from "@/shared/components/FormDialog"
import { Field, Select } from "@/shared/ui/field"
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
    <FormDialog title={`Gộp danh mục ${source.name}`} onClose={onClose}>
      <FormLayout
        error={merge.error}
        pending={merge.isPending}
        disabled={!target}
        submitLabel="Gộp"
        onSubmit={(event) => {
          event.preventDefault()
          merge.mutate(targetId, {
            onSuccess: () => {
              toast.success(`Đã gộp vào ${target?.name}.`)
              onClose()
            },
          })
        }}
      >
        <Field label="Gộp vào">
          {(props) => (
            <Select {...props} autoFocus value={targetId} onChange={(event) => setTargetId(event.target.value)}>
              <option value="">Chọn danh mục</option>
              {toOptions(targets).map((option) => (
                <option key={option.id} value={option.id}>
                  {option.label}
                </option>
              ))}
            </Select>
          )}
        </Field>
        <p className="text-sm">
          Mọi giao dịch, giao dịch định kỳ, ngân sách{hasChildren && ", danh mục con"} của {source.name} sẽ chuyển sang{" "}
          {target?.name ?? "danh mục được chọn"}, rồi {source.name} bị xoá. Ngân sách nào trùng kỳ với ngân sách của danh mục kia thì bị bỏ.
        </p>
        <p className="text-sm font-medium text-expense">Việc này không hoàn tác được.</p>
      </FormLayout>
    </FormDialog>
  )
}
