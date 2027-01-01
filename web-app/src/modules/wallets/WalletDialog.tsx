"use client"

import { zodResolver } from "@hookform/resolvers/zod"
import Link from "next/link"
import { useState } from "react"
import { useForm, useWatch } from "react-hook-form"
import { toast } from "sonner"
import { z } from "zod"
import { AmountField } from "@/shared/components/AmountField"
import { DeleteButton, FormDialog, FormLayout, FormNotice, Toggle } from "@/shared/components/FormDialog"
import { NO_DATE } from "@/shared/lib/clearValues"
import { usePlanLimits } from "@/shared/lib/planLimits"
import { Field, Input, Select } from "@/shared/ui/field"
import { Segmented } from "@/shared/ui/segmented"
import { guessCurrency } from "@/shared/utils/currency"
import { useCreateWallet, useCurrencies, useDeleteWallet, useUpdateWallet, useWallets, isShared, WalletType, type Wallet } from "./wallets.api"

/** Màu theo loại ví, giống `_getWalletColor` bên app. */
const TYPES = [
  { value: String(WalletType.Cash), label: "Tiền mặt", color: "#22C55E" },
  { value: String(WalletType.Bank), label: "Ngân hàng", color: "#14B8A6" },
  { value: String(WalletType.EWallet), label: "Ví điện tử", color: "#EC4899" },
  { value: String(WalletType.Savings), label: "Tiết kiệm", color: "#EF4444" },
  { value: String(WalletType.Credit), label: "Thẻ tín dụng", color: "#6366F1" },
]

const BANKS = ["Vietcombank", "BIDV", "VietinBank", "ACB", "MB Bank", "TPBank", "Sacombank", "Shinhan Bank", "VPBank", "OCB"]

const schema = z
  .object({
    type: z.string(),
    name: z.string().trim().min(1, "Nhập tên ví.").max(100, "Tên ví tối đa 100 ký tự."),
    currency: z.string(),
    initialBalance: z.string(),
    bankName: z.string(),
    targetAmount: z.string(),
    targetDate: z.string(),
    note: z.string().max(500, "Ghi chú tối đa 500 ký tự."),
    creditLimit: z.string(),
    statementDay: z.string(),
    paymentDueDay: z.string(),
    excludeFromTotal: z.boolean(),
    archived: z.boolean(),
  })
  .refine((form) => form.type !== String(WalletType.Credit) || Number(form.creditLimit) > 0, {
    path: ["creditLimit"],
    message: "Nhập hạn mức của thẻ.",
  })
  .refine((form) => form.type !== String(WalletType.Savings) || !form.targetDate || Number(form.targetAmount) > 0, {
    path: ["targetAmount"],
    message: "Có ngày kết thúc thì phải có số tiền mục tiêu.",
  })

const DAYS = Array.from({ length: 31 }, (_, index) => String(index + 1))

const amountText = (value?: number | null) => (value ? String(value) : "")

function DeleteWallet({ wallet, onDone }: { wallet: Wallet; onDone: () => void }) {
  return (
    <DeleteButton
      // API xoá luôn giao dịch của ví. Phải nói ra trước khi bấm.
      question="Xoá ví này cùng mọi giao dịch trong ví? Không khôi phục được."
      done="Đã xoá ví."
      remove={useDeleteWallet(wallet.id)}
      onDone={onDone}
    />
  )
}

export function WalletDialog({ existing, initialType = WalletType.Cash, onClose }: { existing?: Wallet; initialType?: number; onClose: () => void }) {
  const create = useCreateWallet()
  const update = useUpdateWallet()
  const save = existing ? update : create
  const { data: currencies } = useCurrencies()
  const { data: limits } = usePlanLimits()
  const { data: wallets = [] } = useWallets()
  const max = limits?.maxWallets
  // Đang gửi thì thôi: ví vừa tạo xong có thể đã nằm trong danh sách trước khi hộp thoại đóng.
  const full = !existing && !create.isPending && max != null && wallets.filter((wallet) => !isShared(wallet)).length >= max
  const [newId] = useState(() => crypto.randomUUID())

  const { control, register, handleSubmit, formState } = useForm({
    resolver: zodResolver(schema),
    defaultValues: {
      type: String(existing?.walletType ?? initialType),
      name: existing?.name ?? "",
      currency: existing?.currency ?? guessCurrency(),
      // Thẻ tín dụng lưu số nợ thành số dư âm, còn trên form người dùng gõ số nợ.
      initialBalance: amountText(existing && existing.walletType === WalletType.Credit ? -existing.initialBalance : existing?.initialBalance),
      bankName: existing?.bankName ?? "",
      targetAmount: amountText(existing?.targetAmount),
      targetDate: existing?.targetDate?.slice(0, 10) ?? "",
      note: existing?.note ?? "",
      creditLimit: amountText(existing?.creditLimit),
      statementDay: String(existing?.statementDay ?? 0),
      paymentDueDay: String(existing?.paymentDueDay ?? 0),
      excludeFromTotal: existing?.excludeFromTotal ?? false,
      archived: existing ? !existing.isActive : false,
    },
  })
  const { errors, isDirty, dirtyFields } = formState
  const [type, currency] = useWatch({ control, name: ["type", "currency"] })
  const savings = type === String(WalletType.Savings)
  const credit = type === String(WalletType.Credit)

  const done = {
    onSuccess: () => {
      toast.success(existing ? "Đã lưu thay đổi." : "Đã tạo ví.")
      onClose()
    },
  }

  const submit = handleSubmit((form) => {
    const common = {
      name: form.name,
      bankName: form.type === String(WalletType.Bank) ? form.bankName.trim() : undefined,
      note: form.note.trim(),
      excludeFromTotal: form.excludeFromTotal,
      creditLimit: credit ? Number(form.creditLimit) : undefined,
      statementDay: credit ? Number(form.statementDay) : undefined,
      paymentDueDay: credit ? Number(form.paymentDueDay) : undefined,
    }
    const initialBalance = Number(form.initialBalance) * (credit ? -1 : 1)
    if (existing) {
      update.mutate(
        {
          id: existing.id,
          input: {
            ...common,
            // Không động vào thì không gửi: số dư ban đầu có thể âm mà ô này không gõ được dấu trừ.
            initialBalance: dirtyFields.initialBalance ? initialBalance : undefined,
            isActive: dirtyFields.archived ? !form.archived : undefined,
            targetAmount: savings ? Number(form.targetAmount) : undefined,
            targetDate: savings ? (form.targetDate ? `${form.targetDate}T00:00:00Z` : NO_DATE) : undefined,
          },
        },
        done,
      )
      return
    }
    create.mutate(
      {
        ...common,
        id: newId,
        walletType: Number(form.type),
        currency: form.currency,
        color: TYPES.find((item) => item.value === form.type)?.color ?? TYPES[0].color,
        initialBalance,
        targetAmount: savings && Number(form.targetAmount) > 0 ? Number(form.targetAmount) : undefined,
        targetDate: savings && form.targetDate ? `${form.targetDate}T00:00:00Z` : undefined,
      },
      done,
    )
  })

  return (
    <FormDialog title={existing ? "Sửa ví" : "Thêm ví"} onClose={onClose}>
      <FormLayout
        onSubmit={submit}
        error={save.error}
        pending={save.isPending}
        disabled={full || (!!existing && !isDirty)}
        extra={existing && <DeleteWallet wallet={existing} onDone={onClose} />}
      >
        {full && <FormNotice>Gói miễn phí tạo được tối đa {max} ví. Cần gói Premium để tạo thêm. <Link href="/premium" className="font-medium text-primary underline">Xem gói Premium</Link></FormNotice>}
        {!existing && <Segmented label="Loại ví" options={TYPES} value={type} field={register("type")} />}
        <Field label="Tên ví" error={errors.name?.message}>
          {(props) => <Input {...props} autoFocus {...register("name")} />}
        </Field>
        <div className="grid gap-4 sm:grid-cols-2">
          <AmountField control={control} name="initialBalance" label={credit ? "Số nợ ban đầu" : "Số dư ban đầu"} currency={currency} />
          <Field label="Đơn vị tiền tệ">
            {(props) => (
              // Đổi loại tiền của ví đã có giao dịch là sai hết số dư.
              <Select {...props} disabled={!!existing} {...register("currency")}>
                {!currencies?.some((item) => item.code === currency) && <option value={currency}>{currency}</option>}
                {currencies?.map((item) => (
                  <option key={item.code} value={item.code}>
                    {item.code} - {item.name}
                  </option>
                ))}
              </Select>
            )}
          </Field>
        </div>
        {type === String(WalletType.Bank) && (
          <Field label="Ngân hàng">
            {(props) => (
              <>
                <Input {...props} list="banks" autoComplete="off" {...register("bankName")} />
                <datalist id="banks">
                  {BANKS.map((bank) => (
                    <option key={bank} value={bank} />
                  ))}
                </datalist>
              </>
            )}
          </Field>
        )}
        {credit && (
          <>
            <AmountField control={control} name="creditLimit" label="Hạn mức" currency={currency} error={errors.creditLimit?.message} />
            <div className="grid gap-4 sm:grid-cols-2">
              {([["statementDay", "Ngày sao kê"], ["paymentDueDay", "Ngày trả nợ"]] as const).map(([name, label]) => (
                <Field key={name} label={label}>
                  {(props) => (
                    <Select {...props} {...register(name)}>
                      <option value="0">Chưa đặt</option>
                      {DAYS.map((day) => (
                        <option key={day} value={day}>
                          Ngày {day} hằng tháng
                        </option>
                      ))}
                    </Select>
                  )}
                </Field>
              ))}
            </div>
            <p className="text-xs text-muted">
              Mỗi khoản chi bằng thẻ làm số nợ tăng lên, chuyển tiền từ ví khác vào thẻ là trả nợ.
            </p>
          </>
        )}
        {savings && (
          <>
            <div className="grid gap-4 sm:grid-cols-2">
              <AmountField control={control} name="targetAmount" label="Mục tiêu" currency={currency} error={errors.targetAmount?.message} />
              <Field label="Ngày kết thúc">{(props) => <Input type="date" {...props} {...register("targetDate")} />}</Field>
            </div>
            <p className="text-xs text-muted">Bỏ tiền vào ví này là mục tiêu tự tăng. Để trống nếu không đặt mục tiêu.</p>
          </>
        )}
        <Field label="Ghi chú" error={errors.note?.message}>
          {(props) => <Input {...props} {...register("note")} />}
        </Field>
        <Toggle label="Không tính vào tổng" hint="Loại trừ ví này khỏi tổng số dư" {...register("excludeFromTotal")} />
        {existing && (
          <Toggle
            label="Lưu trữ ví"
            hint="Không ghi thêm giao dịch và không tính vào tổng, giao dịch cũ vẫn giữ. Giao dịch định kỳ của ví sẽ tắt."
            {...register("archived")}
          />
        )}
      </FormLayout>
    </FormDialog>
  )
}
