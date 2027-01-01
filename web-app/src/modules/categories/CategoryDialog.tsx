"use client"

import { zodResolver } from "@hookform/resolvers/zod"
import { useForm, useWatch } from "react-hook-form"
import Link from "next/link"
import { useState } from "react"
import { toast } from "sonner"
import { z } from "zod"
import { DeleteButton, FormDialog, FormLayout, FormNotice, Toggle } from "@/shared/components/FormDialog"
import { en, language, t } from "@/shared/lib/i18n"
import { usePlanLimits } from "@/shared/lib/planLimits"
import { TransactionType } from "@/shared/lib/transactionType"
import { Field, Input, Select } from "@/shared/ui/field"
import { Segmented } from "@/shared/ui/segmented"
import { systemName } from "@/shared/utils/systemNames"
import { CategoryIcon, PICKABLE_ICONS } from "./CategoryIcon"
import { useCategoryGroups, useCreateCategory, useDeleteCategory, useUpdateCategory, type Category } from "./categories.api"

const COLORS = [
  "#EF4444", "#F97316", "#F59E0B", "#22C55E", "#14B8A6", "#06B6D4",
  "#2563EB", "#6366F1", "#8B5CF6", "#EC4899", "#A16207", "#64748B",
]

export const CATEGORY_TYPES = [
  { value: String(TransactionType.Expense), label: t("Khoản chi", "Expense") },
  { value: String(TransactionType.Income), label: t("Khoản thu", "Income") },
]

/** API hiểu Guid rỗng là "bỏ danh mục cha", vì thiếu trường nghĩa là không đổi. */
const NO_PARENT = "00000000-0000-0000-0000-000000000000"

const schema = z.object({
  type: z.string(),
  name: z.string().trim().min(1, t("Nhập tên danh mục.", "Enter a category name.")).max(100, t("Tên danh mục tối đa 100 ký tự.", "Category name can't be longer than 100 characters.")),
  groupId: z.string().min(1, t("Chọn nhóm.", "Choose a group.")),
  parentId: z.string(),
  icon: z.string(),
  color: z.string(),
  hidden: z.boolean(),
})

function DeleteCategory({ category, onDone }: { category: Category; onDone: () => void }) {
  return (
    <DeleteButton
      question={t("Xoá danh mục này? Danh mục đang được dùng thì chỉ ẩn được, không xoá được.", "Delete this category? Categories in use can only be hidden, not deleted.")}
      done={t("Đã xoá danh mục.", "Category deleted.")}
      remove={useDeleteCategory(category.id)}
      onDone={onDone}
    />
  )
}

/** `categories` là danh mục dùng được của mình: có sẵn và tự tạo. */
export function CategoryDialog({
  existing,
  initialType,
  categories,
  onClose,
}: {
  existing?: Category
  initialType: number
  categories: Category[]
  onClose: () => void
}) {
  const create = useCreateCategory()
  const update = useUpdateCategory()
  const save = existing ? update : create
  const [newId] = useState(() => crypto.randomUUID())
  const { data: limits } = usePlanLimits()
  const { data: groups = [], error: groupsError } = useCategoryGroups()

  const { control, register, handleSubmit, setValue, formState } = useForm({
    resolver: zodResolver(schema),
    defaultValues: {
      type: String(existing?.transactionType ?? initialType),
      name: existing?.name ?? "",
      groupId: existing?.categoryGroupId ?? "",
      parentId: existing?.parentCategoryId ?? "",
      icon: existing?.icon ?? PICKABLE_ICONS[0],
      color: existing?.color ?? COLORS[0],
      hidden: existing ? !existing.isActive : false,
    },
  })
  const { errors, isDirty, dirtyFields } = formState
  const [type, groupId, parentId, icon, color] = useWatch({ control, name: ["type", "groupId", "parentId", "icon", "color"] })

  // Danh mục cũ vẫn sửa được, gói miễn phí chỉ không tạo thêm được danh mục chi.
  const blocked = !existing && Number(type) === TransactionType.Expense && limits?.canCreateExpenseCategory === false
  const groupsOfType = groups.filter((group) => group.categories.some((c) => c.transactionType === Number(type)))
  // Chỉ hai cấp: đang có con thì không chui vào danh mục khác được.
  const hasChildren = !!existing && categories.some((c) => c.parentCategoryId === existing.id)
  const parents = hasChildren
    ? []
    : categories.filter(
        (c) =>
          c.transactionType === Number(type) &&
          !c.parentCategoryId &&
          c.id !== existing?.id &&
          (c.isActive || c.id === existing?.parentCategoryId) &&
          // Con phải cùng nhóm với cha, mà nhóm thì không đổi được sau khi tạo.
          (!existing || c.categoryGroupId === existing.categoryGroupId),
      )

  const done = {
    onSuccess: () => {
      toast.success(existing ? t("Đã lưu thay đổi.", "Changes saved.") : t("Đã tạo danh mục.", "Category created."))
      onClose()
    },
  }

  const submit = handleSubmit((form) => {
    const common = { name: form.name, icon: form.icon, color: form.color }
    if (existing) {
      update.mutate(
        {
          id: existing.id,
          input: { ...common, isActive: !form.hidden, parentCategoryId: dirtyFields.parentId ? form.parentId || NO_PARENT : undefined },
        },
        done,
      )
      return
    }
    create.mutate(
      {
        ...common,
        id: newId,
        categoryGroupId: form.groupId,
        parentCategoryId: form.parentId || undefined,
        transactionType: Number(form.type),
      },
      done,
    )
  })

  const swatch = "relative cursor-pointer has-checked:ring-2 has-checked:ring-primary has-focus-visible:outline-2 has-focus-visible:outline-primary"

  return (
    <FormDialog title={existing ? t("Sửa danh mục", "Edit category") : t("Thêm danh mục", "Add category")} onClose={onClose}>
      <FormLayout
        onSubmit={submit}
        error={save.error ?? groupsError}
        pending={save.isPending}
        disabled={blocked || (!!existing && !isDirty)}
        extra={existing && <DeleteCategory category={existing} onDone={onClose} />}
      >
        {!existing && (
          <Segmented
            label={t("Loại danh mục", "Category type")}
            options={CATEGORY_TYPES}
            value={type}
            field={register("type", {
              onChange: () => {
                setValue("groupId", "")
                setValue("parentId", "")
              },
            })}
          />
        )}
        {blocked && <FormNotice>{t("Gói miễn phí không tự tạo được danh mục chi. Bạn vẫn dùng được các danh mục có sẵn.", "You can't create expense categories on the free plan. You can still use the built-in ones.")}{" "}<Link href="/premium" className="font-medium text-primary underline">{t("Xem gói Premium", "See Premium plans")}</Link></FormNotice>}
        <div className="flex items-end gap-3">
          <CategoryIcon icon={icon} color={color} className="size-11" />
          <div className="flex-1">
            <Field label={t("Tên danh mục", "Category name")} error={errors.name?.message}>
              {(props) => <Input {...props} autoFocus {...register("name")} />}
            </Field>
          </div>
        </div>
        {parents.length > 0 && (
          <Field label={t("Danh mục cha", "Parent category")}>
            {(props) => (
              <Select
                {...props}
                {...register("parentId", {
                  onChange: (event) => {
                    const parent = parents.find((c) => c.id === event.target.value)
                    if (parent) setValue("groupId", parent.categoryGroupId, { shouldValidate: true })
                  },
                })}
              >
                <option value="">{t("Không có", "None")}</option>
                {[...parents]
                  .sort((a, b) => systemName(a.name).localeCompare(systemName(b.name), language))
                  .map((c) => (
                    <option key={c.id} value={c.id}>
                      {systemName(c.name)}
                    </option>
                  ))}
              </Select>
            )}
          </Field>
        )}
        {hasChildren && <p className="text-xs text-muted">{t("Danh mục này đang có danh mục con nên không đặt được danh mục cha.", "This category has subcategories, so it can't have a parent.")}</p>}
        {!existing && (
          <Field label={t("Nhóm", "Group")} error={errors.groupId?.message}>
            {(props) => (
              // Có cha thì nhóm phải theo cha.
              <Select {...props} value={groupId} disabled={!!parentId} onChange={(event) => setValue("groupId", event.target.value, { shouldValidate: true, shouldDirty: true })}>
                <option value="">{t("Chọn nhóm", "Choose a group")}</option>
                {groupsOfType.map((group) => (
                  <option key={group.id} value={group.id}>
                    {systemName(group.name)}
                  </option>
                ))}
              </Select>
            )}
          </Field>
        )}
        <fieldset>
          <legend className="mb-1.5 text-xs text-muted">{t("Biểu tượng", "Icon")}</legend>
          <div className="grid grid-cols-[repeat(auto-fill,minmax(2.75rem,1fr))] gap-2">
            {PICKABLE_ICONS.map((name) => (
              <label key={name} className={`${swatch} grid place-items-center rounded-xl p-0.5`}>
                <input type="radio" value={name} aria-label={name.replaceAll("_", " ")} className="sr-only" {...register("icon")} />
                <CategoryIcon icon={name} color={icon === name ? color : "var(--muted)"} />
              </label>
            ))}
          </div>
        </fieldset>
        <fieldset>
          <legend className="mb-1.5 text-xs text-muted">{t("Màu", "Color")}</legend>
          <div className="flex flex-wrap gap-2.5">
            {COLORS.map((value) => (
              <label key={value} className={`${swatch} size-8 rounded-full ring-offset-2 ring-offset-card`} style={{ backgroundColor: value }}>
                <input type="radio" value={value} aria-label={t(`Màu ${value}`, en`Color ${value}`)} className="sr-only" {...register("color")} />
              </label>
            ))}
          </div>
        </fieldset>
        {existing && <Toggle label={t("Ẩn danh mục", "Hide category")} hint={t("Không hiện khi chọn danh mục nữa. Giao dịch cũ vẫn giữ nguyên.", "It won't appear when choosing a category. Existing transactions don't change.")} {...register("hidden")} />}
      </FormLayout>
    </FormDialog>
  )
}
