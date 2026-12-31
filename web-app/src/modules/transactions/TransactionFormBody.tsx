"use client"

import { zodResolver } from "@hookform/resolvers/zod"
import { useMemo, useState } from "react"
import { useForm, useWatch } from "react-hook-form"
import { toast } from "sonner"
import { categoryOptions, type Category } from "@/modules/categories"
import { canWrite, type Wallet } from "@/modules/wallets"
import { AmountField } from "@/shared/components/AmountField"
import { FormLayout } from "@/shared/components/FormDialog"
import { isDebt, TransactionType } from "@/shared/lib/transactionType"
import { Field, Input, Select } from "@/shared/ui/field"
import { Segmented } from "@/shared/ui/segmented"
import { dayKey, withDay } from "@/shared/utils/month"
import { DeleteTransaction } from "./DeleteTransaction"
import { TransactionPhotos } from "./TransactionPhotos"
import { transactionSchema, type Tab, type TransactionForm } from "./transaction.schema"
import { useSaveTransaction, type Transaction } from "./transactions.api"

const TABS: { value: Tab; label: string }[] = [
  { value: "expense", label: "Khoản chi" },
  { value: "income", label: "Khoản thu" },
  { value: "debt", label: "Vay/Nợ" },
]

const tabOf = (type: number): Tab => (type === TransactionType.Income ? "income" : isDebt(type) ? "debt" : "expense")

export function TransactionFormBody({
  existing,
  wallets,
  categories,
  defaultWalletId,
  onDone,
}: {
  existing?: Transaction
  wallets: Wallet[]
  categories: Category[]
  defaultWalletId?: string | null
  onDone: () => void
}) {
  // Ví đang ẩn vẫn phải có mặt khi sửa giao dịch của chính nó, không thì ô chọn ví ra trống.
  const usable = wallets.filter((w) => canWrite(w) && (w.isActive || w.id === existing?.walletId))
  const initialWallet =
    usable.find((w) => w.id === (existing?.walletId ?? defaultWalletId)) ?? usable.find((w) => w.isDefault) ?? usable[0]

  const save = useSaveTransaction()
  const [newId] = useState(() => crypto.randomUUID())
  const [openedAt] = useState(() => (existing ? new Date(existing.transactionDate) : new Date()))

  const { control, register, handleSubmit, setValue, formState } = useForm<TransactionForm>({
    resolver: zodResolver(transactionSchema),
    defaultValues: {
      tab: tabOf(existing?.transactionType ?? TransactionType.Expense),
      amount: existing ? String(existing.amount) : "",
      categoryId: existing?.categoryId ?? "",
      walletId: initialWallet?.id ?? "",
      date: dayKey(openedAt),
      note: existing?.note ?? "",
      counterparty: existing?.counterparty ?? "",
    },
  })
  const { errors, isDirty } = formState
  const [tab, walletId, date, categoryId] = useWatch({ control, name: ["tab", "walletId", "date", "categoryId"] })
  const wallet = wallets.find((w) => w.id === walletId)

  const fits = (category: Category, inTab: Tab, inWallet?: Wallet) =>
    // Ví của ai thì dùng danh mục riêng của người đó: chủ ví không có danh mục riêng của mình.
    tabOf(category.transactionType) === inTab && (category.isSystem || category.customerId === inWallet?.customerId) &&
    // Danh mục đã tắt ở ví này; giao dịch cũ thì vẫn giữ được danh mục của nó.
    (category.id === existing?.categoryId || !inWallet?.hiddenCategoryIds.includes(category.id))

  const options = useMemo(
    () =>
      categoryOptions(
        categories.filter((c) => fits(c, tab, wallet) && (c.isActive || c.id === existing?.categoryId)),
      ),
    [categories, tab, wallet, existing?.categoryId],
  )

  const dropUnfitCategory = (nextTab: Tab, nextWallet?: Wallet) => {
    const current = categories.find((c) => c.id === categoryId)
    if (current && !fits(current, nextTab, nextWallet)) setValue("categoryId", "")
  }

  const submit = handleSubmit((form) => {
    const category = categories.find((c) => c.id === form.categoryId)
    if (!category) return
    save.mutate(
      {
        id: existing?.id,
        newId,
        input: {
          walletId: form.walletId,
          categoryId: category.id,
          // Tên giao dịch là tên danh mục, không phải ghi chú — giống app.
          description: category.name,
          amount: Number(form.amount),
          // Lấy từ danh mục, không lấy từ tab: tab Vay/Nợ gồm cả tiền vào lẫn tiền ra.
          transactionType: category.transactionType,
          transactionDate: withDay(form.date, openedAt).toISOString(),
          note: form.note.trim(),
          counterparty: form.tab === "debt" ? form.counterparty.trim() : "",
        },
      },
      {
        onSuccess: () => {
          toast.success(existing ? "Đã lưu thay đổi." : "Đã thêm giao dịch.")
          onDone()
        },
      },
    )
  })

  if (usable.length === 0) {
    return <p className="p-6 text-sm text-muted">Chưa có ví nào để ghi giao dịch. Hãy tạo ví ở trang Ví trước.</p>
  }

  return (
    <FormLayout
      onSubmit={submit}
      error={save.error}
      pending={save.isPending}
      disabled={!!existing && !isDirty}
      extra={existing && <DeleteTransaction tx={existing} onDone={onDone} />}
    >
        <Segmented
          label="Loại giao dịch"
          options={TABS}
          value={tab}
          field={register("tab", { onChange: (event) => dropUnfitCategory(event.target.value, wallet) })}
        />

        <AmountField control={control} name="amount" label="Số tiền" currency={wallet?.currency ?? "VND"} error={errors.amount?.message} autoFocus large />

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

        {tab === "debt" && (
          <Field label="Người vay hoặc cho vay" error={errors.counterparty?.message}>
            {(props) => <Input {...props} {...register("counterparty")} />}
          </Field>
        )}

        <div className="grid gap-4 sm:grid-cols-2">
          <Field label="Ví" error={errors.walletId?.message}>
            {(props) => (
              <Select
                {...props}
                {...register("walletId", {
                  onChange: (event) => dropUnfitCategory(tab, wallets.find((w) => w.id === event.target.value)),
                })}
              >
                {usable.map((item) => (
                  <option key={item.id} value={item.id}>
                    {item.name}
                    {item.currency !== "VND" && ` (${item.currency})`}
                  </option>
                ))}
              </Select>
            )}
          </Field>
          <Field label="Ngày" error={errors.date?.message}>
            {(props) => <Input type="date" {...props} {...register("date")} />}
          </Field>
        </div>
        {date > dayKey(new Date()) && (
          <p className="text-xs text-warning">Ngày này chưa tới, nên khoản này chưa tính vào số dư và ngân sách.</p>
        )}

        <Field label="Ghi chú">{(props) => <Input {...props} {...register("note")} />}</Field>
        {existing && <TransactionPhotos tx={existing} />}
    </FormLayout>
  )
}
