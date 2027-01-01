"use client"

import { zodResolver } from "@hookform/resolvers/zod"
import { ArrowLeftRight } from "lucide-react"
import { useState } from "react"
import { useForm, useWatch } from "react-hook-form"
import { toast } from "sonner"
import { z } from "zod"
import { useCategories, useCategoryOptions } from "@/modules/categories"
import { isShared, useWallets, type Wallet } from "@/modules/wallets"
import { AmountField } from "@/shared/components/AmountField"
import { FormDialog, FormLayout } from "@/shared/components/FormDialog"
import { QueryView } from "@/shared/components/states"
import { useConvert } from "@/shared/lib/exchangeRate"
import { errorMessage } from "@/shared/lib/http"
import { TransactionType } from "@/shared/lib/transactionType"
import { Button } from "@/shared/ui/button"
import { Field, Input, Select } from "@/shared/ui/field"
import { guessCurrency } from "@/shared/utils/currency"
import { formatMoney } from "@/shared/utils/money"
import { dayKey, withDay } from "@/shared/utils/month"
import { useCreateTransfer } from "./transactions.api"

const schemaFor = (needsReceived: (from: string, to: string) => boolean) =>
  z
    .object({
      from: z.string().min(1, "Chọn ví chuyển."),
      to: z.string().min(1, "Chọn ví nhận."),
      amount: z.string().refine((value) => Number(value) > 0, "Nhập số tiền lớn hơn 0."),
      received: z.string(),
      date: z.string().min(1, "Chọn ngày."),
      note: z.string(),
      fee: z.string(),
      feeCategory: z.string(),
    })
    .refine((form) => !needsReceived(form.from, form.to) || Number(form.received) > 0, {
      path: ["received"],
      message: "Nhập số tiền thực nhận.",
    })
    .refine((form) => !(Number(form.fee) > 0) || form.feeCategory !== "", { path: ["feeCategory"], message: "Chọn danh mục của phí." })

function TransferForm({ wallets, fromWalletId, onDone }: { wallets: Wallet[]; fromWalletId?: string | null; onDone: () => void }) {
  const save = useCreateTransfer()
  const [ids] = useState(() => ({ outgoingId: crypto.randomUUID(), incomingId: crypto.randomUUID() }))
  const [feeId] = useState(() => crypto.randomUUID())
  const [hasFee, setHasFee] = useState(false)
  const { data: categories = [] } = useCategories()
  const toOptions = useCategoryOptions()
  const convert = useConvert()
  const [openedAt] = useState(() => new Date())
  const currencyOf = (id: string) => wallets.find((wallet) => wallet.id === id)?.currency
  const needsReceived = (from: string, to: string) => !!from && !!to && currencyOf(from) !== currencyOf(to)

  const { control, register, handleSubmit, setValue, formState } = useForm({
    resolver: zodResolver(schemaFor(needsReceived)),
    defaultValues: {
      from: wallets.some((wallet) => wallet.id === fromWalletId) ? (fromWalletId as string) : "",
      to: "",
      amount: "",
      received: "",
      date: dayKey(openedAt),
      note: "",
      fee: "",
      feeCategory: "",
    },
  })
  const { errors } = formState
  const [from, to, date, amount] = useWatch({ control, name: ["from", "to", "date", "amount"] })
  const differ = needsReceived(from, to)

  const source = wallets.find((wallet) => wallet.id === from)
  const feeCategories = categories.filter(
    (c) =>
      c.transactionType === TransactionType.Expense && c.isActive && !source?.hiddenCategoryIds.includes(c.id) &&
      (c.isSystem || c.customerId === wallets[0].customerId),
  )
  const addFee = () => {
    setHasFee(true)
    // Không có danh mục "phí" sẵn; hoá đơn là chỗ gần nghĩa nhất, người dùng đổi được.
    setValue("feeCategory", feeCategories.find((c) => c.isSystem && c.name === "Hoá đơn & Tiện ích")?.id ?? "")
  }
  const removeFee = () => {
    setHasFee(false)
    setValue("fee", "")
    setValue("feeCategory", "")
  }

  const option = (wallet: Wallet) => (
    <option key={wallet.id} value={wallet.id}>
      {wallet.name} ({formatMoney(wallet.balance, wallet.currency)})
    </option>
  )

  return (
    <FormLayout
      error={save.error}
      pending={save.isPending}
      onSubmit={handleSubmit((form) =>
        save.mutate(
          {
            ...ids,
            fromWalletId: form.from,
            toWalletId: form.to,
            amount: Number(form.amount),
            receivedAmount: needsReceived(form.from, form.to) ? Number(form.received) : undefined,
            transactionDate: withDay(form.date, openedAt).toISOString(),
            note: form.note.trim() || undefined,
            fee:
              Number(form.fee) > 0
                ? {
                    id: feeId,
                    walletId: form.from,
                    categoryId: form.feeCategory,
                    description: categories.find((c) => c.id === form.feeCategory)?.name ?? "",
                    amount: Number(form.fee),
                    transactionType: TransactionType.Expense,
                    transactionDate: withDay(form.date, openedAt).toISOString(),
                    note: "Phí chuyển tiền",
                    counterparty: "",
                    excludeFromReport: false,
                  }
                : undefined,
          },
          {
            onSuccess: ({ feeFailed }) => {
              if (feeFailed) toast.error("Đã chuyển tiền, nhưng chưa ghi được phí. Hãy ghi phí thành một khoản chi.")
              else toast.success("Đã chuyển tiền.")
              onDone()
            },
          },
        ),
      )}
    >
      <Field label="Từ ví" error={errors.from?.message}>
        {(props) => (
          <Select {...props} {...register("from", { onChange: (event) => event.target.value === to && setValue("to", "") })}>
            <option value="">Chọn ví</option>
            {wallets.map(option)}
          </Select>
        )}
      </Field>
      <Field label="Đến ví" error={errors.to?.message}>
        {(props) => (
          <Select {...props} {...register("to")}>
            <option value="">Chọn ví</option>
            {wallets.filter((wallet) => wallet.id !== from).map(option)}
          </Select>
        )}
      </Field>
      <AmountField control={control} name="amount" label="Số tiền chuyển" currency={currencyOf(from) ?? guessCurrency()} error={errors.amount?.message} large />
      {differ && (
        <>
          <AmountField control={control} name="received" label="Số tiền nhận" currency={currencyOf(to) ?? guessCurrency()} error={errors.received?.message} />
          <p className="text-xs text-muted">
            Hai ví khác loại tiền ({currencyOf(from)} → {currencyOf(to)}) nên phải nhập số tiền thực nhận.{" "}
            {Number(amount) > 0 && (
              <button
                type="button"
                className="font-medium text-primary hover:underline disabled:opacity-50"
                disabled={convert.isPending}
                onClick={() =>
                  convert.mutate(
                    { amount: Number(amount), from: currencyOf(from)!, to: currencyOf(to)! },
                    {
                      onSuccess: (value) => setValue("received", value, { shouldDirty: true, shouldValidate: true }),
                      onError: (error) => toast.error(errorMessage(error)),
                    },
                  )
                }
              >
                Tính theo tỉ giá tham khảo
              </button>
            )}
          </p>
        </>
      )}
      {hasFee ? (
        <div className="flex flex-col gap-3 rounded-xl bg-subtle p-3">
          <div className="grid gap-4 sm:grid-cols-2">
            <AmountField control={control} name="fee" label="Phí chuyển tiền" currency={currencyOf(from) ?? guessCurrency()} autoFocus />
            <Field label="Danh mục của phí" error={errors.feeCategory?.message}>
              {(props) => (
                <Select {...props} {...register("feeCategory")}>
                  <option value="">Chọn danh mục</option>
                  {toOptions(feeCategories).map((item) => (
                    <option key={item.id} value={item.id}>
                      {item.label}
                    </option>
                  ))}
                </Select>
              )}
            </Field>
          </div>
          <p className="text-xs text-muted">
            Phí được ghi thành một khoản chi riêng ở ví nguồn.{" "}
            <button type="button" className="font-medium text-primary hover:underline" onClick={removeFee}>
              Bỏ phí
            </button>
          </p>
        </div>
      ) : (
        <button type="button" className="self-start text-sm font-medium text-primary hover:underline" onClick={addFee}>
          Thêm phí chuyển tiền
        </button>
      )}
      <Field label="Ngày" error={errors.date?.message}>
        {(props) => <Input type="date" {...props} {...register("date")} />}
      </Field>
      {date > dayKey(new Date()) && <p className="text-xs text-warning">Ngày này chưa tới, nên số dư hai ví chưa đổi.</p>}
      <Field label="Ghi chú">{(props) => <Input {...props} {...register("note")} />}</Field>
    </FormLayout>
  )
}

export function TransferButton({ fromWalletId }: { fromWalletId?: string | null }) {
  const [open, setOpen] = useState(false)
  const query = useWallets()
  return (
    <>
      <Button variant="outline" className="h-11" onClick={() => setOpen(true)}>
        <ArrowLeftRight /> Chuyển tiền
      </Button>
      {open && (
        <FormDialog title="Chuyển tiền" onClose={() => setOpen(false)}>
          <QueryView query={query}>
            {(all) => {
              const own = all.filter((wallet) => !isShared(wallet) && wallet.isActive)
              return own.length < 2 ? (
                <p className="p-6 text-sm text-muted">Cần ít nhất 2 ví để chuyển tiền. Hãy tạo thêm ví trước.</p>
              ) : (
                <TransferForm wallets={own} fromWalletId={fromWalletId} onDone={() => setOpen(false)} />
              )
            }}
          </QueryView>
        </FormDialog>
      )}
    </>
  )
}
