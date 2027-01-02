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
import { en, t } from "@/shared/lib/i18n"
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
      from: z.string().min(1, t("Chọn ví chuyển.", "Choose the wallet to transfer from.")),
      to: z.string().min(1, t("Chọn ví nhận.", "Choose the wallet to transfer to.")),
      amount: z.string().refine((value) => Number(value) > 0, t("Nhập số tiền lớn hơn 0.", "Enter an amount greater than 0.")),
      received: z.string(),
      date: z.string().min(1, t("Chọn ngày.", "Choose a date.")),
      note: z.string(),
      fee: z.string(),
      feeCategory: z.string(),
    })
    .refine((form) => !needsReceived(form.from, form.to) || Number(form.received) > 0, {
      path: ["received"],
      message: t("Nhập số tiền thực nhận.", "Enter the amount received."),
    })
    .refine((form) => !(Number(form.fee) > 0) || form.feeCategory !== "", { path: ["feeCategory"], message: t("Chọn danh mục của phí.", "Choose a category for the fee.") })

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
                    note: t("Phí chuyển tiền", "Transfer fee"),
                    counterparty: "",
                    excludeFromReport: false,
                  }
                : undefined,
          },
          {
            onSuccess: ({ feeFailed }) => {
              if (feeFailed) toast.error(t("Đã chuyển tiền, nhưng chưa ghi được phí. Hãy ghi phí thành một khoản chi.", "The transfer is done, but the fee couldn't be recorded. Please record it as an expense."))
              else toast.success(t("Đã chuyển tiền.", "Transfer done."))
              onDone()
            },
          },
        ),
      )}
    >
      <Field label={t("Từ ví", "From wallet")} error={errors.from?.message}>
        {(props) => (
          <Select {...props} {...register("from", { onChange: (event) => event.target.value === to && setValue("to", "") })}>
            <option value="">{t("Chọn ví", "Choose a wallet")}</option>
            {wallets.map(option)}
          </Select>
        )}
      </Field>
      <Field label={t("Đến ví", "To wallet")} error={errors.to?.message}>
        {(props) => (
          <Select {...props} {...register("to")}>
            <option value="">{t("Chọn ví", "Choose a wallet")}</option>
            {wallets.filter((wallet) => wallet.id !== from).map(option)}
          </Select>
        )}
      </Field>
      <AmountField control={control} name="amount" label={t("Số tiền chuyển", "Amount to transfer")} currency={currencyOf(from) ?? guessCurrency()} error={errors.amount?.message} large />
      {differ && (
        <>
          <AmountField control={control} name="received" label={t("Số tiền nhận", "Amount received")} currency={currencyOf(to) ?? guessCurrency()} error={errors.received?.message} />
          <p className="text-xs text-muted">
            {t(`Hai ví khác loại tiền (${currencyOf(from)} → ${currencyOf(to)}) nên phải nhập số tiền thực nhận.`, en`The wallets use different currencies (${currencyOf(from)} → ${currencyOf(to)}), so please enter the amount received.`)}{" "}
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
                {t("Tính theo tỉ giá tham khảo", "Use the reference rate")}
              </button>
            )}
          </p>
        </>
      )}
      {hasFee ? (
        <div className="flex flex-col gap-3 rounded-xl bg-subtle p-3">
          <div className="grid gap-4 sm:grid-cols-2">
            <AmountField control={control} name="fee" label={t("Phí chuyển tiền", "Transfer fee")} currency={currencyOf(from) ?? guessCurrency()} autoFocus />
            <Field label={t("Danh mục của phí", "Fee category")} error={errors.feeCategory?.message}>
              {(props) => (
                <Select {...props} {...register("feeCategory")}>
                  <option value="">{t("Chọn danh mục", "Choose a category")}</option>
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
            {t("Phí được ghi thành một khoản chi riêng ở ví nguồn.", "The fee is recorded as a separate expense in the source wallet.")}{" "}
            <button type="button" className="font-medium text-primary hover:underline" onClick={removeFee}>
              {t("Bỏ phí", "Remove fee")}
            </button>
          </p>
        </div>
      ) : (
        <button type="button" className="self-start rounded-lg bg-primary/10 px-3 py-1.5 text-sm font-medium text-primary hover:bg-primary/20" onClick={addFee}>
          {t("Thêm phí chuyển tiền", "Add a transfer fee")}
        </button>
      )}
      <Field label={t("Ngày", "Date")} error={errors.date?.message}>
        {(props) => <Input type="date" {...props} {...register("date")} />}
      </Field>
      {date > dayKey(new Date()) && <p className="text-xs text-warning">{t("Ngày này chưa tới, nên số dư hai ví chưa đổi.", "This date is in the future, so the balances haven't changed yet.")}</p>}
      <Field label={t("Ghi chú", "Note")}>{(props) => <Input {...props} {...register("note")} />}</Field>
    </FormLayout>
  )
}

export function TransferButton({ fromWalletId }: { fromWalletId?: string | null }) {
  const [open, setOpen] = useState(false)
  const query = useWallets()
  return (
    <>
      <Button variant="outline" className="h-11" onClick={() => setOpen(true)}>
        <ArrowLeftRight /> {t("Chuyển tiền", "Transfer")}
      </Button>
      {open && (
        <FormDialog title={t("Chuyển tiền", "Transfer")} onClose={() => setOpen(false)}>
          <QueryView query={query}>
            {(all) => {
              const own = all.filter((wallet) => !isShared(wallet) && wallet.isActive)
              return own.length < 2 ? (
                <p className="p-6 text-sm text-muted">{t("Cần ít nhất 2 ví để chuyển tiền. Hãy tạo thêm ví trước.", "You need at least 2 wallets to transfer. Please create another one first.")}</p>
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
