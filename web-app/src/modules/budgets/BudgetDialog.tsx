"use client"

import { zodResolver } from "@hookform/resolvers/zod"
import { ChevronLeft, ChevronRight } from "lucide-react"
import { useState } from "react"
import { useForm, useWatch } from "react-hook-form"
import { toast } from "sonner"
import { z } from "zod"
import { categoryOptions, useCategories } from "@/modules/categories"
import { isShared, useWallets } from "@/modules/wallets"
import { AmountField } from "@/shared/components/AmountField"
import { DeleteButton, FormDialog, FormLayout, Toggle } from "@/shared/components/FormDialog"
import { useSessionUser } from "@/shared/lib/session"
import { TransactionType } from "@/shared/lib/transactionType"
import { Field, Input, Select } from "@/shared/ui/field"
import { Segmented } from "@/shared/ui/segmented"
import { currentMonth, dayKey, monthKey, type Month } from "@/shared/utils/month"
import { periodLabel, PeriodType, shiftPeriod } from "@/shared/utils/period"
import { useCreateBudget, useDeleteBudget, useUpdateBudget, type Budget } from "./budgets.api"

const TYPES = [
  { value: String(PeriodType.Week), label: "Tuần" },
  { value: String(PeriodType.Month), label: "Tháng" },
  { value: String(PeriodType.Quarter), label: "Quý" },
  { value: String(PeriodType.Year), label: "Năm" },
  { value: String(PeriodType.Custom), label: "Tuỳ chỉnh" },
]
const isCustom = (type: string) => type === String(PeriodType.Custom)

const schema = z
  .object({
    categoryId: z.string(),
    amount: z.string().refine((value) => Number(value) > 0, "Nhập hạn mức lớn hơn 0."),
    type: z.string(),
    /** Một ngày bất kỳ trong kỳ đang chọn. */
    reference: z.string(),
    start: z.string(),
    end: z.string(),
    isRecurring: z.boolean(),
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
  const { data: wallets, error: walletsError } = useWallets()
  // Server cũng lấy loại tiền của ví mặc định; hiện ra đây để người dùng biết hạn mức tính bằng gì.
  const currency = existing?.currency ?? wallets?.find((wallet) => wallet.isDefault && !isShared(wallet))?.currency ?? "VND"

  const { control, register, handleSubmit, setValue, formState } = useForm({
    resolver: zodResolver(schema),
    defaultValues: {
      categoryId: existing?.categoryId ?? "",
      amount: existing ? String(existing.amount) : "",
      type: String(existing?.periodType ?? PeriodType.Month),
      reference: monthKey(month) === monthKey(currentMonth()) ? dayKey(new Date()) : `${monthKey(month)}-15`,
      start: existing?.startDate.slice(0, 10) ?? "",
      end: existing?.endDate.slice(0, 10) ?? "",
      isRecurring: existing?.isRecurring ?? false,
    },
  })
  const { errors, isDirty } = formState
  const [categoryId, type, reference] = useWatch({ control, name: ["categoryId", "type", "reference"] })

  // Chỉ đặt hạn mức cho khoản chi, và không lấy danh mục riêng của người chia sẻ ví cho mình.
  const usable = categories.filter(
    (c) => c.transactionType === TransactionType.Expense && c.isActive && (c.isSystem || c.customerId === user?.id),
  )
  const children = categories.filter((c) => !!categoryId && c.parentCategoryId === categoryId).map((c) => c.name)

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
    create.mutate(
      {
        id: newId,
        name: usable.find((c) => c.id === form.categoryId)?.name ?? "Tổng cộng",
        categoryId: form.categoryId || undefined,
        currency,
        amount: Number(form.amount),
        periodType: Number(form.type),
        referenceDate: custom ? undefined : utcDay(form.reference),
        startDate: custom ? utcDay(form.start) : undefined,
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
    setValue("reference", shiftPeriod(Number(type), reference, by), { shouldDirty: true })
  }

  return (
    <FormDialog title={existing ? `Sửa ngân sách ${existing.categoryName ?? existing.name}` : "Thêm ngân sách"} onClose={onClose}>
      <FormLayout
        onSubmit={submit}
        error={save.error ?? walletsError}
        pending={save.isPending}
        // Chưa biết loại tiền thì chưa cho lưu.
        disabled={existing ? !isDirty : !wallets}
        extra={existing && <DeleteBudget budget={existing} onDone={onClose} />}
      >
        {!existing && (
          <Field label="Danh mục">
            {(props) => (
              <Select {...props} {...register("categoryId", { onChange: clearError })}>
                <option value="">Tổng cộng (mọi khoản chi)</option>
                {categoryOptions(usable).map((option) => (
                  <option key={option.id} value={option.id}>
                    {option.label}
                  </option>
                ))}
              </Select>
            )}
          </Field>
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
                  {periodLabel(Number(type), reference)}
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
