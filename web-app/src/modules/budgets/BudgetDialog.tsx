"use client"

import { zodResolver } from "@hookform/resolvers/zod"
import { ChevronLeft, ChevronRight } from "lucide-react"
import { useState } from "react"
import { useForm, useWatch } from "react-hook-form"
import { toast } from "sonner"
import { z } from "zod"
import { useCategories, useCategoryOptions } from "@/modules/categories"
import { isShared, useWallets } from "@/modules/wallets"
import { AmountField } from "@/shared/components/AmountField"
import { DeleteButton, FormDialog, FormLayout, Toggle } from "@/shared/components/FormDialog"
import { useSessionUser } from "@/shared/lib/session"
import { TransactionType } from "@/shared/lib/transactionType"
import { Field, Input } from "@/shared/ui/field"
import { Segmented } from "@/shared/ui/segmented"
import { mainCurrency } from "@/shared/utils/currency"
import { dayInMonth, type Month } from "@/shared/utils/month"
import { periodLabel, PeriodType, shiftPeriod } from "@/shared/utils/period"
import { useCreateBudget, useDeleteBudget, useUpdateBudget, budgetName, type Budget } from "./budgets.api"

const TYPES = [
  { value: String(PeriodType.Week), label: "Tuần" },
  { value: String(PeriodType.Month), label: "Tháng" },
  { value: String(PeriodType.Quarter), label: "Quý" },
  { value: String(PeriodType.Year), label: "Năm" },
  { value: String(PeriodType.Custom), label: "Tuỳ chỉnh" },
]
const SCOPES = [
  { value: "total", label: "Tổng cộng" },
  { value: "categories", label: "Danh mục" },
  { value: "remaining", label: "Còn lại" },
]
const SCOPE_HINTS: Record<string, string> = {
  total: "Mọi khoản chi trong kỳ.",
  categories: "Chọn một hoặc nhiều danh mục dùng chung hạn mức này.",
  remaining: "Mọi khoản chi ở danh mục chưa có ngân sách riêng trong cùng kỳ.",
}
/** Server chỉ nhận tên dài tối đa 100 ký tự. */
const joinNames = (names: string[]) => {
  const all = names.join(", ")
  return all.length <= 100 ? all : `${all.slice(0, 99)}…`
}
const isCustom = (type: string) => type === String(PeriodType.Custom)

const schema = z
  .object({
    scope: z.string(),
    categoryIds: z.array(z.string()),
    amount: z.string().refine((value) => Number(value) > 0, "Nhập hạn mức lớn hơn 0."),
    type: z.string(),
    /** Một ngày bất kỳ trong kỳ đang chọn. */
    reference: z.string(),
    start: z.string(),
    end: z.string(),
    isRecurring: z.boolean(),
  })
  .refine((form) => form.scope !== "categories" || form.categoryIds.length > 0, {
    path: ["categoryIds"],
    message: "Chọn ít nhất một danh mục.",
  })
  .refine((form) => !isCustom(form.type) || !!form.start, { path: ["start"], message: "Chọn ngày bắt đầu." })
  .refine((form) => !isCustom(form.type) || (!!form.end && form.end >= form.start), {
    path: ["end"],
    message: "Chọn ngày kết thúc sau ngày bắt đầu.",
  })

function DeleteBudget({ budget, onDone }: { budget: Budget; onDone: () => void }) {
  return (
    <DeleteButton
      question="Xoá ngân sách này? Giao dịch của bạn không bị ảnh hưởng."
      done="Đã xoá ngân sách."
      remove={useDeleteBudget(budget.id)}
      onDone={onDone}
    />
  )
}

/** Ngày theo lịch gửi bằng 0 giờ UTC: server cắt về ngày theo UTC. */
const utcDay = (day: string) => `${day}T00:00:00Z`

export function BudgetDialog({ existing, month, onClose }: { existing?: Budget; month: Month; onClose: () => void }) {
  const create = useCreateBudget()
  const update = useUpdateBudget()
  const save = existing ? update : create
  const [newId] = useState(() => crypto.randomUUID())
  const user = useSessionUser()
  const { data: categories = [] } = useCategories()
  const toOptions = useCategoryOptions()
  const { data: wallets, error: walletsError } = useWallets()
  // Server cũng lấy loại tiền của ví mặc định; hiện ra đây để người dùng biết hạn mức tính bằng gì.
  const currency = existing?.currency ?? mainCurrency(wallets?.filter((wallet) => !isShared(wallet)))

  const { control, register, handleSubmit, setValue, formState } = useForm({
    resolver: zodResolver(schema),
    defaultValues: {
      scope: "total",
      categoryIds: existing?.categoryId ? [existing.categoryId, ...(existing.extraCategoryIds ?? [])] : [],
      amount: existing ? String(existing.amount) : "",
      type: String(existing?.periodType ?? PeriodType.Month),
      reference: dayInMonth(month),
      start: existing?.startDate.slice(0, 10) ?? "",
      end: existing?.endDate.slice(0, 10) ?? "",
      isRecurring: existing?.isRecurring ?? false,
    },
  })
  const { errors, isDirty } = formState
  const [scope, categoryIds, type, reference] = useWatch({ control, name: ["scope", "categoryIds", "type", "reference"] })

  // Chỉ đặt hạn mức cho khoản chi, và không lấy danh mục riêng của người chia sẻ ví cho mình.
  const usable = categories.filter(
    (c) => c.transactionType === TransactionType.Expense && c.isActive && (c.isSystem || c.customerId === user?.id),
  )
  const picking = scope === "categories"
  const children = categories
    .filter((c) => (existing || picking) && !!c.parentCategoryId && categoryIds.includes(c.parentCategoryId))
    .map((c) => c.name)

  const done = {
    onSuccess: () => {
      toast.success(existing ? "Đã lưu thay đổi." : "Đã tạo ngân sách.")
      onClose()
    },
  }

  const submit = handleSubmit((form) => {
    if (existing) {
      update.mutate({ id: existing.id, input: { amount: Number(form.amount), isRecurring: form.isRecurring } }, done)
      return
    }
    const custom = isCustom(form.type)
    // Đã chọn danh mục cha thì danh mục con nằm sẵn trong đó.
    const chosen = picking
      ? usable.filter((c) => form.categoryIds.includes(c.id) && !form.categoryIds.includes(c.parentCategoryId ?? ""))
      : []
    const [first, ...rest] = chosen
    const isRemaining = form.scope === "remaining"
    create.mutate(
      {
        id: newId,
        name: isRemaining ? "Các danh mục còn lại" : joinNames(chosen.map((c) => c.name)) || "Tổng cộng",
        categoryId: first?.id,
        extraCategoryIds: rest.map((c) => c.id),
        isRemaining,
        currency,
        amount: Number(form.amount),
        periodType: Number(form.type),
        referenceDate: custom ? undefined : utcDay(form.reference),
        startDate: custom ? utcDay(form.start) : undefined,
        monthStartDay: month.startDay,
        endDate: custom ? utcDay(form.end) : undefined,
        isRecurring: form.isRecurring,
      },
      done,
    )
  })

  // Lỗi "đã có ngân sách trong khoảng…" nói về lựa chọn cũ, đổi danh mục hay kỳ là phải bỏ đi.
  const clearError = () => save.reset()
  const move = (by: number) => {
    clearError()
    setValue("reference", shiftPeriod(Number(type), reference, by, month.startDay), { shouldDirty: true })
  }

  return (
    <FormDialog title={existing ? `Sửa ngân sách ${budgetName(existing)}` : "Thêm ngân sách"} onClose={onClose}>
      <FormLayout
        onSubmit={submit}
        error={save.error ?? walletsError}
        pending={save.isPending}
        // Chưa biết loại tiền thì chưa cho lưu.
        disabled={existing ? !isDirty : !wallets}
        extra={existing && <DeleteBudget budget={existing} onDone={onClose} />}
      >
        {!existing && (
          <div className="flex flex-col gap-2">
            <Segmented label="Áp dụng cho" options={SCOPES} value={scope} field={register("scope", { onChange: clearError })} />
            <p className="text-xs text-muted">{SCOPE_HINTS[scope]}</p>
            {picking && (
              <fieldset className="max-h-56 overflow-y-auto rounded-xl border p-2">
                <legend className="sr-only">Danh mục</legend>
                {toOptions(usable).map((option) => (
                  <label key={option.id} className="flex items-center gap-3 rounded-lg px-2 py-2 text-sm hover:bg-subtle">
                    <input
                      type="checkbox"
                      value={option.id}
                      className="size-4 accent-primary"
                      {...register("categoryIds", { onChange: clearError })}
                    />
                    {option.label}
                  </label>
                ))}
              </fieldset>
            )}
            {errors.categoryIds && <p className="text-xs text-expense">{errors.categoryIds.message}</p>}
          </div>
        )}
        {children.length > 0 && <p className="text-xs text-muted">Tính cả khoản chi ở danh mục con: {children.join(", ")}</p>}

        <AmountField control={control} name="amount" label="Hạn mức" currency={currency} error={errors.amount?.message} autoFocus large />

        {!existing && (
          <>
            <Segmented label="Loại kỳ" options={TYPES} value={type} field={register("type", { onChange: clearError })} />
            {isCustom(type) ? (
              <div className="grid gap-4 sm:grid-cols-2">
                <Field label="Từ ngày" error={errors.start?.message}>
                  {(props) => <Input type="date" {...props} {...register("start")} />}
                </Field>
                <Field label="Đến ngày" error={errors.end?.message}>
                  {(props) => <Input type="date" {...props} {...register("end")} />}
                </Field>
              </div>
            ) : (
              <div className="flex items-center justify-between rounded-xl border px-1 py-1">
                <button type="button" aria-label="Kỳ trước" className="rounded-lg p-2.5 hover:bg-subtle" onClick={() => move(-1)}>
                  <ChevronLeft className="size-4" />
                </button>
                <span aria-live="polite" className="text-sm font-bold">
                  {periodLabel(Number(type), reference, month.startDay)}
                </span>
                <button type="button" aria-label="Kỳ sau" className="rounded-lg p-2.5 hover:bg-subtle" onClick={() => move(1)}>
                  <ChevronRight className="size-4" />
                </button>
              </div>
            )}
          </>
        )}

        <Toggle
          label="Lặp lại"
          hint="Hết kỳ này, hệ thống tự tạo kỳ kế tiếp cùng độ dài và cùng hạn mức."
          {...register("isRecurring")}
        />
        {existing && (
          <p className="text-xs text-muted">Không đổi được danh mục và kỳ áp dụng sau khi tạo. Muốn đổi thì xoá ngân sách này rồi tạo lại.</p>
        )}
      </FormLayout>
    </FormDialog>
  )
}
