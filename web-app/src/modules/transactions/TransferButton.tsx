"use client"

import { zodResolver } from "@hookform/resolvers/zod"
import { ArrowLeftRight } from "lucide-react"
import { useState } from "react"
import { useForm, useWatch } from "react-hook-form"
import { toast } from "sonner"
import { z } from "zod"
import { isShared, useWallets, type Wallet } from "@/modules/wallets"
import { AmountField } from "@/shared/components/AmountField"
import { FormDialog, FormLayout } from "@/shared/components/FormDialog"
import { QueryView } from "@/shared/components/states"
import { Button } from "@/shared/ui/button"
import { Field, Input, Select } from "@/shared/ui/field"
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
    })
    .refine((form) => !needsReceived(form.from, form.to) || Number(form.received) > 0, {
      path: ["received"],
      message: "Nhập số tiền thực nhận.",
    })

function TransferForm({ wallets, fromWalletId, onDone }: { wallets: Wallet[]; fromWalletId?: string | null; onDone: () => void }) {
  const save = useCreateTransfer()
  const [ids] = useState(() => ({ outgoingId: crypto.randomUUID(), incomingId: crypto.randomUUID() }))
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
    },
  })
  const { errors } = formState
  const [from, to, date] = useWatch({ control, name: ["from", "to", "date"] })
  const differ = needsReceived(from, to)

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
          },
          {
            onSuccess: () => {
              toast.success("Đã chuyển tiền.")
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
      <AmountField control={control} name="amount" label="Số tiền chuyển" currency={currencyOf(from) ?? "VND"} error={errors.amount?.message} large />
      {differ && (
        <>
          <AmountField control={control} name="received" label="Số tiền nhận" currency={currencyOf(to) ?? "VND"} error={errors.received?.message} />
          <p className="text-xs text-muted">
            Hai ví khác loại tiền ({currencyOf(from)} → {currencyOf(to)}) nên phải tự nhập số tiền thực nhận.
          </p>
        </>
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
