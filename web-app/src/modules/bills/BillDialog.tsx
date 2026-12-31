"use client"

import { zodResolver } from "@hookform/resolvers/zod"
import { useState } from "react"
import { useForm, useWatch } from "react-hook-form"
import { toast } from "sonner"
import { z } from "zod"
import { categoryOptions, useCategories, type Category } from "@/modules/categories"
import { isShared, useWallets, type Wallet } from "@/modules/wallets"
import { AmountField } from "@/shared/components/AmountField"
import { FormDialog, FormLayout } from "@/shared/components/FormDialog"
import { LoadError, Skeleton } from "@/shared/components/states"
import { TransactionType } from "@/shared/lib/transactionType"
import { Field, Input, Select } from "@/shared/ui/field"
import { dayKey } from "@/shared/utils/month"
import { FREQUENCIES, isMonthBased, useCreateBill, useUpdateBill, type Bill } from "./bills.api"

const base = {
  description: z.string().trim().min(1, "Nhập tên hoá đơn.").max(255, "Tên hoá đơn tối đa 255 ký tự."),
  amount: z.string().refine((value) => Number(value) > 0, "Nhập số tiền lớn hơn 0."),
  frequency: z.string(),
}

const createSchema = z
  .object({
    ...base,
    categoryId: z.string().min(1, "Chọn danh mục."),
    walletId: z.string().min(1, "Chọn ví."),
    start: z.string().min(1, "Chọn hạn trả đầu tiên."),
    end: z.string(),
  })
  .refine((form) => !form.end || form.end >= form.start, { path: ["end"], message: "Ngày kết thúc phải từ hạn trả đầu tiên trở đi." })

const editSchema = z.object({ ...base, dayOfMonth: z.string() })

const FrequencyOptions = () =>
  FREQUENCIES.map((item) => (
    <option key={item.value} value={item.value}>
      {item.label}
    </option>
  ))

/** 0 giờ ở máy người dùng, để hạn trả rơi đúng ngày họ chọn. */
const localMidnight = (day: string) => new Date(`${day}T00:00:00`).toISOString()

function CreateForm({ wallets, categories, onDone }: { wallets: Wallet[]; categories: Category[]; onDone: () => void }) {
  const create = useCreateBill()
  const [id] = useState(() => crypto.randomUUID())
  const { control, register, handleSubmit, setValue, formState } = useForm({
    resolver: zodResolver(createSchema),
    defaultValues: {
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
  const [walletId, categoryId] = useWatch({ control, name: ["walletId", "categoryId"] })
  const wallet = wallets.find((w) => w.id === walletId)
  const options = categoryOptions(categories.filter((c) => !wallet?.hiddenCategoryIds.includes(c.id)))

  if (wallets.length === 0) return <p className="p-6 text-sm text-muted">Chưa có ví nào để trả hoá đơn. Hãy tạo ví ở trang Ví trước.</p>

  const submit = handleSubmit((form) =>
    create.mutate(
      {
        id,
        description: form.description,
        amount: Number(form.amount),
        categoryId: form.categoryId,
        walletId: form.walletId,
        frequency: Number(form.frequency),
        startDate: localMidnight(form.start),
        endDate: form.end ? localMidnight(form.end) : undefined,
      },
      {
        onSuccess: () => {
          toast.success("Đã tạo hoá đơn.")
          onDone()
        },
      },
    ),
  )

  return (
    <FormLayout onSubmit={submit} error={create.error} pending={create.isPending}>
      <Field label="Tên hoá đơn" error={errors.description?.message}>
        {(props) => <Input {...props} {...register("description")} autoFocus placeholder="Ví dụ: Tiền điện" />}
      </Field>
      <AmountField control={control} name="amount" label="Số tiền mỗi kỳ" currency={wallet?.currency ?? "VND"} error={errors.amount?.message} />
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
        <Field label="Hạn trả đầu tiên" error={errors.start?.message}>
          {(props) => <Input type="date" {...props} {...register("start")} />}
        </Field>
        <Field label="Kết thúc (có thể bỏ trống)" error={errors.end?.message}>
          {(props) => <Input type="date" {...props} {...register("end")} />}
        </Field>
      </div>
      <p className="text-xs text-muted">Số tiền sửa được mỗi lần trả. Hoá đơn chỉ ghi vào sổ khi bạn bấm Trả.</p>
    </FormLayout>
  )
}

function EditForm({ bill, onDone }: { bill: Bill; onDone: () => void }) {
  const update = useUpdateBill()
  const { control, register, handleSubmit, formState } = useForm({
    resolver: zodResolver(editSchema),
    defaultValues: {
      description: bill.description,
      amount: String(bill.amount),
      frequency: String(bill.frequency),
      dayOfMonth: String(bill.dayOfMonth ?? new Date(bill.nextRunDate).getDate()),
    },
  })
  const { errors, isDirty, dirtyFields } = formState
  const monthly = isMonthBased(Number(useWatch({ control, name: "frequency" })))

  const submit = handleSubmit((form) =>
    update.mutate(
      {
        id: bill.id,
        input: {
          description: form.description,
          amount: Number(form.amount),
          frequency: Number(form.frequency),
          // Gửi ngày trả là kỳ đang chờ dời theo, nên chỉ gửi khi người dùng đổi hoặc trước đó chưa có.
          dayOfMonth: monthly && (dirtyFields.dayOfMonth || !bill.dayOfMonth) ? Number(form.dayOfMonth) : undefined,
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
    <FormLayout onSubmit={submit} error={update.error} pending={update.isPending} disabled={!isDirty}>
      <Field label="Tên hoá đơn" error={errors.description?.message}>
        {(props) => <Input {...props} {...register("description")} />}
      </Field>
      <AmountField control={control} name="amount" label="Số tiền mỗi kỳ" currency={bill.walletCurrency ?? "VND"} error={errors.amount?.message} />
      <div className="grid gap-4 sm:grid-cols-2">
        <Field label="Lặp lại">
          {(props) => (
            <Select {...props} {...register("frequency")}>
              <FrequencyOptions />
            </Select>
          )}
        </Field>
        {monthly && (
          <Field label="Ngày trả trong tháng">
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
        {[bill.categoryName, bill.walletName].filter(Boolean).join(" • ")}. Danh mục và ví không đổi được; muốn đổi thì xoá hoá đơn
        rồi tạo lại.
      </p>
    </FormLayout>
  )
}

export function BillDialog({ existing, onClose }: { existing?: Bill; onClose: () => void }) {
  const walletQuery = useWallets()
  const categoryQuery = useCategories()
  const error = walletQuery.error ?? categoryQuery.error

  return (
    <FormDialog title={existing ? "Sửa hoá đơn" : "Thêm hoá đơn"} onClose={onClose}>
      {existing ? (
        <EditForm bill={existing} onDone={onClose} />
      ) : walletQuery.data && categoryQuery.data ? (
        <CreateForm
          wallets={walletQuery.data.filter((w) => !isShared(w) && w.isActive)}
          categories={ownExpenses(categoryQuery.data, walletQuery.data)}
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

/** API trả cả danh mục riêng của người chia sẻ ví; hoá đơn chỉ dùng danh mục của mình. */
function ownExpenses(categories: Category[], wallets: Wallet[]) {
  const me = wallets.find((w) => !isShared(w))?.customerId
  return categories.filter(
    (c) => c.isActive && c.transactionType === TransactionType.Expense && (c.isSystem || c.customerId === me),
  )
}
