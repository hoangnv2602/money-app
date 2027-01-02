"use client"

import { zodResolver } from "@hookform/resolvers/zod"
import { ChevronsUpDown } from "lucide-react"
import { useForm, useWatch } from "react-hook-form"
import Link from "next/link"
import { useId, useState } from "react"
import { toast } from "sonner"
import { z } from "zod"
import { DeleteButton, FormDialog, FormLayout, FormNotice, Toggle } from "@/shared/components/FormDialog"
import { language, t } from "@/shared/lib/i18n"
import { usePlanLimits } from "@/shared/lib/planLimits"
import { TransactionType } from "@/shared/lib/transactionType"
import { Field, Input, Select } from "@/shared/ui/field"
import { Segmented } from "@/shared/ui/segmented"
import { systemName } from "@/shared/utils/systemNames"
import { CategoryIcon } from "./CategoryIcon"
import { CategoryIconPicker } from "./CategoryIconPicker"
import { categoryLook, guessIcon, iconColor } from "./categoryLook"
import { useCategoryGroups, useCreateCategory, useDeleteCategory, useUpdateCategory, type Category } from "./categories.api"

const DEFAULT_ICON = "star"
/** Không hỏi người dùng nhóm: web không hiện nhóm ở đâu cả, server thì bắt buộc phải có. */
const PERSONAL_GROUP = "Chi tiêu cá nhân"

export const CATEGORY_TYPES = [
  { value: String(TransactionType.Expense), label: t("Khoản chi", "Expense") },
  { value: String(TransactionType.Income), label: t("Khoản thu", "Income") },
]

/** API hiểu Guid rỗng là "bỏ danh mục cha", vì thiếu trường nghĩa là không đổi. */
const NO_PARENT = "00000000-0000-0000-0000-000000000000"

const schema = z.object({
  type: z.string(),
  name: z.string().trim().min(1, t("Nhập tên danh mục.", "Enter a category name.")).max(100, t("Tên danh mục tối đa 100 ký tự.", "Category name can't be longer than 100 characters.")),
  parentId: z.string(),
  icon: z.string(),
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
      parentId: existing?.parentCategoryId ?? "",
      icon: existing ? categoryLook(existing.name, existing.icon).icon : DEFAULT_ICON,
      hidden: existing ? !existing.isActive : false,
    },
  })
  const { errors, isDirty, dirtyFields } = formState
  const [type, parentId, icon] = useWatch({ control, name: ["type", "parentId", "icon"] })
  // Đoán icon theo tên đang gõ, tới khi người dùng tự chọn.
  const [iconPicked, setIconPicked] = useState(!!existing)
  const [pickingIcon, setPickingIcon] = useState(false)
  const pickerId = useId()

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

  const groupId = (parents.find((c) => c.id === parentId)?.categoryGroupId ?? (groupsOfType.find((group) => group.name === PERSONAL_GROUP) ?? groupsOfType[0])?.id)

  const done = {
    onSuccess: () => {
      toast.success(existing ? t("Đã lưu thay đổi.", "Changes saved.") : t("Đã tạo danh mục.", "Category created."))
      onClose()
    },
  }

  const submit = handleSubmit((form) => {
    const common = { name: form.name, icon: form.icon, color: iconColor(form.icon) }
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
    if (!groupId) return
    create.mutate(
      {
        ...common,
        id: newId,
        categoryGroupId: groupId,
        parentCategoryId: form.parentId || undefined,
        transactionType: Number(form.type),
      },
      done,
    )
  })

  return (
    <FormDialog title={existing ? t("Sửa danh mục", "Edit category") : t("Thêm danh mục", "Add category")} onClose={onClose}>
      <FormLayout
        onSubmit={submit}
        error={save.error ?? groupsError}
        pending={save.isPending}
        disabled={blocked || (!existing && !groupId) || (!!existing && !isDirty)}
        extra={existing && <DeleteCategory category={existing} onDone={onClose} />}
      >
        {!existing && (
          <Segmented
            label={t("Loại danh mục", "Category type")}
            options={CATEGORY_TYPES}
            value={type}
            field={register("type", {
              onChange: () => {
                setValue("parentId", "")
              },
            })}
          />
        )}
        {blocked && <FormNotice>{t("Gói miễn phí không tự tạo được danh mục chi. Bạn vẫn dùng được các danh mục có sẵn.", "You can't create expense categories on the free plan. You can still use the built-in ones.")}{" "}<Link href="/premium" className="font-medium text-primary underline">{t("Xem gói Premium", "See Premium plans")}</Link></FormNotice>}
        <div className="flex items-end gap-3">
          <button
            type="button"
            aria-label={t("Chọn biểu tượng", "Choose an icon")}
            aria-expanded={pickingIcon}
            aria-controls={pickerId}
            onClick={() => setPickingIcon(!pickingIcon)}
            className="flex shrink-0 items-center gap-1 rounded-full bg-subtle p-1.5 text-muted"
          >
            <CategoryIcon icon={icon} className="size-11" />
            <ChevronsUpDown aria-hidden className="size-4" />
          </button>
          <div className="min-w-0 flex-1">
            <Field label={t("Tên danh mục", "Category name")} error={errors.name?.message}>
              {(props) => (
                <Input
                  {...props}
                  autoFocus
                  {...register("name", {
                    onChange: (event) => {
                      if (!iconPicked) setValue("icon", guessIcon(event.target.value) ?? DEFAULT_ICON)
                    },
                  })}
                />
              )}
            </Field>
          </div>
        </div>
        {pickingIcon && (
          <CategoryIconPicker
            id={pickerId}
            icon={icon}
            onPick={(picked) => {
              setValue("icon", picked, { shouldDirty: true })
              setIconPicked(true)
              setPickingIcon(false)
            }}
          />
        )}
        {parents.length > 0 && (
          <Field label={t("Danh mục cha", "Parent category")}>
            {(props) => (
              <Select
                {...props}
                {...register("parentId")}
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
        {existing && <Toggle label={t("Ẩn danh mục", "Hide category")} hint={t("Không hiện khi chọn danh mục nữa. Giao dịch cũ vẫn giữ nguyên.", "It won't appear when choosing a category. Existing transactions don't change.")} {...register("hidden")} />}
      </FormLayout>
    </FormDialog>
  )
}
