"use client"

import { zodResolver } from "@hookform/resolvers/zod"
import { useState } from "react"
import { useForm, useWatch } from "react-hook-form"
import { toast } from "sonner"
import { z } from "zod"
import { useCategories, useCategoryOptions, type Category } from "@/modules/categories"
import { isShared, useWallets, type Wallet } from "@/modules/wallets"
import { AmountField } from "@/shared/components/AmountField"
import { DeleteButton, FormDialog, FormLayout } from "@/shared/components/FormDialog"
import { LoadError, Skeleton } from "@/shared/components/states"
import { isDebt, TransactionType } from "@/shared/lib/transactionType"
import { Field, Input, Select } from "@/shared/ui/field"
import { Segmented } from "@/shared/ui/segmented"
import { guessCurrency } from "@/shared/utils/currency"
import { dayKey } from "@/shared/utils/month"
import { FREQUENCIES, isMonthBased, useCreateRule, useDeleteRule, useUpdateRule, type RecurringRule } from "./recurring.api"

const TABS = [
  { value: "expense", label: "Khoản chi" },
  { value: "income", label: "Khoản thu" },
  { value: "debt", label: "Vay/Nợ" },
]
const tabOf = (type: number) => (type === TransactionType.Income ? "income" : isDebt(type) ? "debt" : "expense")

const base = {
  description: z.string().trim().min(1, "Nhập nội dung.").max(255, "Nội dung tối đa 255 ký tự."),
  amount: z.string().refine((value) => Number(value) > 0, "Nhập số tiền lớn hơn 0."),
  frequency: z.string(),
}

const createSchema = z
  .object({
    ...base,
    tab: z.string(),
    categoryId: z.string().min(1, "Chọn danh mục."),
    walletId: z.string().min(1, "Chọn ví."),
    start: z.string().min(1, "Chọn ngày bắt đầu."),
    end: z.string(),
  })
  .refine((form) => !form.end || form.end >= form.start, { path: ["end"], message: "Ngày kết thúc phải từ ngày bắt đầu trở đi." })

const editSchema = z.object({ ...base, dayOfMonth: z.string() })

const FrequencyOptions = () =>
  FREQUENCIES.map((item) => (
    <option key={item.value} value={item.value}>
      {item.label}
    </option>
  ))

/** 0 giờ ở máy người dùng, để hạn trả rơi đúng ngày họ chọn. */
const localMidnight = (day: string) => new Date(`${day}T00:00:00`).toISOString()

function CreateForm({ isBill, wallets, categories, onDone }: { isBill: boolean; wallets: Wallet[]; categories: Category[]; onDone: () => void }) {
  const create = useCreateRule()
  const [id] = useState(() => crypto.randomUUID())
  const { control, register, handleSubmit, setValue, formState } = useForm({
    resolver: zodResolver(createSchema),
    defaultValues: {
      tab: "expense",
      description: "",
      amount: "",
      frequency: "4",
      categoryId: "",
      walletId: (wallets.find((w) => w.isDefault) ?? wallets[0])?.id ?? "",
      start: dayKey(new Date()),
      end: "",
    },
  })
  const { errors } = formState
  const [tab, walletId, categoryId] = useWatch({ control, name: ["tab", "walletId", "categoryId"] })
  const wallet = wallets.find((w) => w.id === walletId)
  const toOptions = useCategoryOptions()
  const options = toOptions(categories.filter((c) => tabOf(c.transactionType) === tab && !wallet?.hiddenCategoryIds.includes(c.id)))

  if (wallets.length === 0) return <p className="p-6 text-sm text-muted">Chưa có ví nào để ghi vào. Hãy tạo ví ở trang Ví trước.</p>

  const submit = handleSubmit((form) =>
    create.mutate(
      {
        id,
        description: form.description,
        amount: Number(form.amount),
        categoryId: form.categoryId,
        walletId: form.walletId,
        // Lấy từ danh mục: tab Vay/Nợ gồm cả tiền vào lẫn tiền ra.
        transactionType: categories.find((c) => c.id === form.categoryId)?.transactionType ?? TransactionType.Expense,
        isBill,
        frequency: Number(form.frequency),
        startDate: localMidnight(form.start),
        endDate: form.end ? localMidnight(form.end) : undefined,
      },
      {
        onSuccess: () => {
          toast.success(isBill ? "Đã tạo hoá đơn." : "Đã tạo giao dịch định kỳ.")
          onDone()
        },
      },
    ),
  )

  return (
    <FormLayout onSubmit={submit} error={create.error} pending={create.isPending}>
      {!isBill && (
        <Segmented label="Loại giao dịch" options={TABS} value={tab} field={register("tab", { onChange: () => setValue("categoryId", "") })} />
      )}
      <Field label={isBill ? "Tên hoá đơn" : "Nội dung"} error={errors.description?.message}>
        {(props) => <Input {...props} {...register("description")} autoFocus placeholder={isBill ? "Ví dụ: Tiền điện" : "Ví dụ: Tiền nhà hằng tháng"} />}
      </Field>
      <AmountField control={control} name="amount" label="Số tiền mỗi kỳ" currency={wallet?.currency ?? guessCurrency()} error={errors.amount?.message} />
      <div className="grid gap-4 sm:grid-cols-2">
        <Field label="Danh mục" error={errors.categoryId?.message}>
          {(props) => (
            <Select {...props} {...register("categoryId")}>
              <option value="">Chọn danh mục</option>
              {options.map((option) => (
                <option key={option.id} value={option.id}>
                  {option.label}
                </option>
              ))}
            </Select>
          )}
        </Field>
        <Field label="Ví" error={errors.walletId?.message}>
          {(props) => (
            <Select
              {...props}
              {...register("walletId", {
                onChange: (event) => {
                  const next = wallets.find((w) => w.id === event.target.value)
                  if (next?.hiddenCategoryIds.includes(categoryId)) setValue("categoryId", "")
                },
              })}
            >
              {wallets.map((item) => (
                <option key={item.id} value={item.id}>
                  {item.name}
                  {item.currency !== "VND" && ` (${item.currency})`}
                </option>
              ))}
            </Select>
          )}
        </Field>
      </div>
      <Field label="Lặp lại">
        {(props) => (
          <Select {...props} {...register("frequency")}>
            <FrequencyOptions />
          </Select>
        )}
      </Field>
      <div className="grid gap-4 sm:grid-cols-2">
        <Field label={isBill ? "Hạn trả đầu tiên" : "Bắt đầu từ"} error={errors.start?.message}>
          {(props) => <Input type="date" {...props} {...register("start")} />}
        </Field>
        <Field label="Kết thúc (có thể bỏ trống)" error={errors.end?.message}>
          {(props) => <Input type="date" {...props} {...register("end")} />}
        </Field>
      </div>
      <p className="text-xs text-muted">
        {isBill
          ? "Số tiền sửa được mỗi lần trả. Hoá đơn chỉ ghi vào sổ khi bạn bấm Trả."
          : "Tới hạn là hệ thống tự ghi giao dịch này vào ví, kể cả khi bạn không mở web."}
      </p>
    </FormLayout>
  )
}

function DeleteRule({ rule, onDone }: { rule: RecurringRule; onDone: () => void }) {
  const remove = useDeleteRule()
  return (
    <DeleteButton
      question="Xoá quy tắc này? Các giao dịch đã ghi trước đó vẫn được giữ lại."
      done="Đã xoá giao dịch định kỳ."
      remove={{ isPending: remove.isPending, mutate: (_, options) => remove.mutate(rule.id, options) }}
      onDone={onDone}
    />
  )
}

function EditForm({ rule, onDone }: { rule: RecurringRule; onDone: () => void }) {
  const update = useUpdateRule()
  const { control, register, handleSubmit, formState } = useForm({
    resolver: zodResolver(editSchema),
    defaultValues: {
      description: rule.description,
      amount: String(rule.amount),
      frequency: String(rule.frequency),
      dayOfMonth: String(rule.dayOfMonth ?? new Date(rule.nextRunDate).getDate()),
    },
  })
  const { errors, isDirty, dirtyFields } = formState
  const monthly = isMonthBased(Number(useWatch({ control, name: "frequency" })))

  const submit = handleSubmit((form) =>
    update.mutate(
      {
        id: rule.id,
        input: {
          description: form.description,
          amount: Number(form.amount),
          frequency: Number(form.frequency),
          // Gửi ngày trả là kỳ đang chờ dời theo, nên chỉ gửi khi người dùng đổi hoặc trước đó chưa có.
          dayOfMonth: monthly && (dirtyFields.dayOfMonth || !rule.dayOfMonth) ? Number(form.dayOfMonth) : undefined,
        },
      },
      {
        onSuccess: () => {
          toast.success("Đã lưu thay đổi.")
          onDone()
        },
      },
    ),
  )

  return (
    <FormLayout
      onSubmit={submit}
      error={update.error}
      pending={update.isPending}
      disabled={!isDirty}
      // Hoá đơn xoá ở nút ba chấm của nó.
      extra={!rule.isBill && <DeleteRule rule={rule} onDone={onDone} />}
    >
      <Field label={rule.isBill ? "Tên hoá đơn" : "Nội dung"} error={errors.description?.message}>
        {(props) => <Input {...props} {...register("description")} />}
      </Field>
      <AmountField control={control} name="amount" label="Số tiền mỗi kỳ" currency={rule.walletCurrency ?? guessCurrency()} error={errors.amount?.message} />
      <div className="grid gap-4 sm:grid-cols-2">
        <Field label="Lặp lại">
          {(props) => (
            <Select {...props} {...register("frequency")}>
              <FrequencyOptions />
            </Select>
          )}
        </Field>
        {monthly && (
          <Field label={rule.isBill ? "Ngày trả trong tháng" : "Ngày trong tháng"}>
            {(props) => (
              <Select {...props} {...register("dayOfMonth")}>
                {Array.from({ length: 31 }, (_, index) => (
                  <option key={index} value={index + 1}>
                    Ngày {index + 1}
                  </option>
                ))}
              </Select>
            )}
          </Field>
        )}
      </div>
      <p className="text-xs text-muted">
        {[rule.categoryName, rule.walletName].filter(Boolean).join(" • ")}. Danh mục và ví không đổi được; muốn đổi thì xoá rồi
        tạo lại.
      </p>
    </FormLayout>
  )
}

export function RuleDialog({ isBill, existing, onClose }: { isBill: boolean; existing?: RecurringRule; onClose: () => void }) {
  const walletQuery = useWallets()
  const categoryQuery = useCategories()
  const error = walletQuery.error ?? categoryQuery.error

  return (
    <FormDialog
      title={isBill ? (existing ? "Sửa hoá đơn" : "Thêm hoá đơn") : existing ? "Sửa giao dịch định kỳ" : "Thêm giao dịch định kỳ"}
      onClose={onClose}
    >
      {existing ? (
        <EditForm rule={existing} onDone={onClose} />
      ) : walletQuery.data && categoryQuery.data ? (
        <CreateForm
          isBill={isBill}
          wallets={walletQuery.data.filter((w) => !isShared(w) && w.isActive)}
          categories={ownCategories(categoryQuery.data, walletQuery.data)}
          onDone={onClose}
        />
      ) : (
        <div className="p-5">
          {error ? (
            <LoadError
              error={error}
              onRetry={() => {
                void walletQuery.refetch()
                void categoryQuery.refetch()
              }}
            />
          ) : (
            <Skeleton />
          )}
        </div>
      )}
    </FormDialog>
  )
}

/** API trả cả danh mục riêng của người chia sẻ ví; ở đây chỉ dùng danh mục của mình. */
function ownCategories(categories: Category[], wallets: Wallet[]) {
  const me = wallets.find((w) => !isShared(w))?.customerId
  return categories.filter((c) => c.isActive && (c.isSystem || c.customerId === me))
}
