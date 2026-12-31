"use client"

import { zodResolver } from "@hookform/resolvers/zod"
import { useMemo, useState } from "react"
import { Controller, useForm, useWatch } from "react-hook-form"
import { toast } from "sonner"
import type { Category } from "@/modules/categories"
import { canWrite, type Wallet } from "@/modules/wallets"
import { errorMessage } from "@/shared/lib/http"
import { Button } from "@/shared/ui/button"
import { Field, Input, Select } from "@/shared/ui/field"
import { cn } from "@/shared/utils/cn"
import { dayKey, withDay } from "@/shared/utils/month"
import { AmountInput } from "./AmountInput"
import { DeleteButton } from "./DeleteButton"
import { transactionSchema, type Tab, type TransactionForm } from "./transaction.schema"
import { isDebt, TransactionType, useSaveTransaction, type Transaction } from "./transactions.api"

const TABS: { value: Tab; label: string }[] = [
  { value: "expense", label: "Khoản chi" },
  { value: "income", label: "Khoản thu" },
  { value: "debt", label: "Vay/Nợ" },
]

const tabOf = (type: number): Tab => (type === TransactionType.Income ? "income" : isDebt(type) ? "debt" : "expense")

/** Danh mục cha rồi tới các con của nó, thụt vào để thấy cây. */
function categoryOptions(categories: Category[]) {
  const ids = new Set(categories.map((category) => category.id))
  const compare = (a: Category, b: Category) => a.name.localeCompare(b.name, "vi")
  const roots = categories.filter((c) => !c.parentCategoryId || !ids.has(c.parentCategoryId)).sort(compare)
  return roots.flatMap((root) => [
    { id: root.id, label: root.name },
    ...categories
      .filter((child) => child.parentCategoryId === root.id)
      .sort(compare)
      .map((child) => ({ id: child.id, label: `\u00a0\u00a0\u00a0└ ${child.name}` })),
  ])
}

export function TransactionFormBody({
  existing,
  wallets,
  categories,
  defaultWalletId,
  onDirtyChange,
  onDone,
}: {
  existing?: Transaction
  wallets: Wallet[]
  categories: Category[]
  defaultWalletId?: string | null
  onDirtyChange: (dirty: boolean) => void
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
    tabOf(category.transactionType) === inTab && (category.isSystem || category.customerId === inWallet?.customerId)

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
    return <p className="p-6 text-sm text-muted">Chưa có ví nào để ghi giao dịch. Hãy tạo ví trên app điện thoại trước.</p>
  }

  return (
    // onChange nổi lên từ mọi ô nhập, đủ để biết đã gõ gì chưa mà không phải nghe từng ô.
    <form onSubmit={submit} onChange={() => onDirtyChange(true)} noValidate className="flex min-h-0 flex-col">
      <div className="flex flex-col gap-4 overflow-y-auto p-5">
        <div role="radiogroup" aria-label="Loại giao dịch" className="grid grid-cols-3 gap-1 rounded-xl bg-subtle p-1">
          {TABS.map((item) => (
            <label
              key={item.value}
              className={cn(
                "cursor-pointer rounded-lg py-2 text-center text-sm font-medium has-focus-visible:outline-2 has-focus-visible:outline-primary",
                tab === item.value ? "bg-primary text-white" : "text-muted",
              )}
            >
              <input
                type="radio"
                value={item.value}
                className="sr-only"
                {...register("tab", { onChange: () => dropUnfitCategory(item.value, wallet) })}
              />
              {item.label}
            </label>
          ))}
        </div>

        <Field label={`Số tiền (${wallet?.currency === "VND" ? "đ" : wallet?.currency})`} error={errors.amount?.message}>
          {(props) => (
            <Controller
              control={control}
              name="amount"
              render={({ field }) => (
                <AmountInput
                  {...props}
                  autoFocus
                  value={field.value}
                  currency={wallet?.currency ?? "VND"}
                  onBlur={field.onBlur}
                  onChange={field.onChange}
                  className="h-14 text-2xl font-bold"
                />
              )}
            />
          )}
        </Field>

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

        {save.error && (
          <p role="alert" className="rounded-xl bg-expense/10 px-3.5 py-2.5 text-sm text-expense">
            {errorMessage(save.error)}
          </p>
        )}
      </div>

      <footer className="flex items-center gap-3 border-t p-4">
        {existing && <DeleteButton tx={existing} onDone={onDone} />}
        <Button type="submit" className="ml-auto min-w-28" disabled={save.isPending || (!!existing && !isDirty)}>
          {save.isPending ? "Đang lưu…" : "Lưu"}
        </Button>
      </footer>
    </form>
  )
}
