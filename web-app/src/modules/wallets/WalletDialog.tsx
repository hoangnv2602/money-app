"use client"

import { zodResolver } from "@hookform/resolvers/zod"
import Link from "next/link"
import { ChevronsUpDown } from "lucide-react"
import { useId, useState } from "react"
import { useForm, useWatch } from "react-hook-form"
import { toast } from "sonner"
import { z } from "zod"
import { CategoryIconPicker, IconArt } from "@/modules/categories"
import { AmountField } from "@/shared/components/AmountField"
import { DeleteButton, FormDialog, FormLayout, FormNotice, Toggle } from "@/shared/components/FormDialog"
import { NO_DATE } from "@/shared/lib/clearValues"
import { en, plural, t } from "@/shared/lib/i18n"
import { usePlanLimits } from "@/shared/lib/planLimits"
import { Field, Input, Select } from "@/shared/ui/field"
import { Segmented } from "@/shared/ui/segmented"
import { guessCurrency } from "@/shared/utils/currency"
import { currencyName } from "@/shared/utils/systemNames"
import { walletLook } from "./WalletIcon"
import { useCreateWallet, useCurrencies, useDeleteWallet, useUpdateWallet, useWallets, isShared, WalletType, type Wallet } from "./wallets.api"

/** Màu theo loại ví, giống `_getWalletColor` bên app. */
const TYPES = [
  { value: String(WalletType.Cash), label: t("Tiền mặt", "Cash"), color: "#22C55E" },
  { value: String(WalletType.Bank), label: t("Ngân hàng", "Bank"), color: "#14B8A6" },
  { value: String(WalletType.EWallet), label: t("Ví điện tử", "E-wallet"), color: "#EC4899" },
  { value: String(WalletType.Savings), label: t("Tiết kiệm", "Savings"), color: "#EF4444" },
  { value: String(WalletType.Credit), label: t("Thẻ tín dụng", "Credit card"), color: "#6366F1" },
]

const BANKS = ["Vietcombank", "BIDV", "VietinBank", "ACB", "MB Bank", "TPBank", "Sacombank", "Shinhan Bank", "VPBank", "OCB"]

const schema = z
  .object({
    type: z.string(),
    icon: z.string(),
    name: z.string().trim().min(1, t("Nhập tên ví.", "Enter a wallet name.")).max(100, t("Tên ví tối đa 100 ký tự.", "Wallet name can't be longer than 100 characters.")),
    currency: z.string(),
    initialBalance: z.string(),
    bankName: z.string(),
    targetAmount: z.string(),
    targetDate: z.string(),
    note: z.string().max(500, t("Ghi chú tối đa 500 ký tự.", "Notes can't be longer than 500 characters.")),
    creditLimit: z.string(),
    statementDay: z.string(),
    paymentDueDay: z.string(),
    excludeFromTotal: z.boolean(),
    archived: z.boolean(),
  })
  .refine((form) => form.type !== String(WalletType.Credit) || Number(form.creditLimit) > 0, {
    path: ["creditLimit"],
    message: t("Nhập hạn mức của thẻ.", "Enter the card's credit limit."),
  })
  .refine((form) => form.type !== String(WalletType.Savings) || !form.targetDate || Number(form.targetAmount) > 0, {
    path: ["targetAmount"],
    message: t("Có ngày kết thúc thì phải có số tiền mục tiêu.", "An end date needs a goal amount."),
  })

const DAYS = Array.from({ length: 31 }, (_, index) => String(index + 1))

const amountText = (value?: number | null) => (value ? String(value) : "")

function DeleteWallet({ wallet, onDone }: { wallet: Wallet; onDone: () => void }) {
  return (
    <DeleteButton
      // API xoá luôn giao dịch của ví. Phải nói ra trước khi bấm.
      question={t("Xoá ví này cùng mọi giao dịch trong ví? Không khôi phục được.", "Delete this wallet and all its transactions? This can't be undone.")}
      done={t("Đã xoá ví.", "Wallet deleted.")}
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

  const [pickingIcon, setPickingIcon] = useState(false)
  const pickerId = useId()

  const { control, register, handleSubmit, setValue, formState } = useForm({
    resolver: zodResolver(schema),
    defaultValues: {
      type: String(existing?.walletType ?? initialType),
      name: existing?.name ?? "",
      icon: existing?.icon ?? "",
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
  const [type, currency, name, icon] = useWatch({ control, name: ["type", "currency", "name", "icon"] })
  const typeColor = TYPES.find((item) => item.value === type)?.color ?? TYPES[0].color
  const look = walletLook({ name, walletType: Number(type), icon, color: existing?.color ?? typeColor })
  const savings = type === String(WalletType.Savings)
  const credit = type === String(WalletType.Credit)

  const done = {
    onSuccess: () => {
      toast.success(existing ? t("Đã lưu thay đổi.", "Changes saved.") : t("Đã tạo ví.", "Wallet created."))
      onClose()
    },
  }

  const submit = handleSubmit((form) => {
    const common = {
      name: form.name,
      icon: form.icon || undefined,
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
        color: typeColor,
        initialBalance,
        targetAmount: savings && Number(form.targetAmount) > 0 ? Number(form.targetAmount) : undefined,
        targetDate: savings && form.targetDate ? `${form.targetDate}T00:00:00Z` : undefined,
      },
      done,
    )
  })

  return (
    <FormDialog title={existing ? t("Sửa ví", "Edit wallet") : t("Thêm ví", "Add wallet")} onClose={onClose}>
      <FormLayout
        onSubmit={submit}
        error={save.error}
        pending={save.isPending}
        disabled={full || (!!existing && !isDirty)}
        extra={existing && <DeleteWallet wallet={existing} onDone={onClose} />}
      >
        {full && <FormNotice>{t(`Gói miễn phí tạo được tối đa ${max} ví. Cần gói Premium để tạo thêm.`, en`The free plan allows up to ${plural(max, "wallet")}. You need Premium to create more.`)}{" "}<Link href="/premium" className="font-medium text-primary underline">{t("Xem gói Premium", "See Premium plans")}</Link></FormNotice>}
        {!existing && <Segmented label={t("Loại ví", "Wallet type")} options={TYPES} value={type} field={register("type")} />}
        <div className="flex items-end gap-3">
          <button
            type="button"
            aria-label={t("Chọn biểu tượng", "Choose an icon")}
            aria-expanded={pickingIcon}
            aria-controls={pickerId}
            onClick={() => setPickingIcon(!pickingIcon)}
            className="flex shrink-0 items-center gap-1 rounded-full bg-subtle p-1.5 text-muted"
          >
            <IconArt art={look.icon} color={look.color} className="size-11" />
            <ChevronsUpDown aria-hidden className="size-4" />
          </button>
          <div className="min-w-0 flex-1">
            <Field label={t("Tên ví", "Wallet name")} error={errors.name?.message}>
              {(props) => <Input {...props} autoFocus {...register("name")} />}
            </Field>
          </div>
        </div>
        {pickingIcon && (
          <CategoryIconPicker
            id={pickerId}
            icon={look.icon}
            forWallet
            onPick={(picked) => {
              setValue("icon", picked, { shouldDirty: true })
              setPickingIcon(false)
            }}
          />
        )}
        <div className="grid gap-4 sm:grid-cols-2">
          <AmountField control={control} name="initialBalance" label={credit ? t("Số nợ ban đầu", "Starting debt") : t("Số dư ban đầu", "Starting balance")} currency={currency} />
          <Field label={t("Đơn vị tiền tệ", "Currency")}>
            {(props) => (
              // Đổi loại tiền của ví đã có giao dịch là sai hết số dư.
              <Select {...props} disabled={!!existing} {...register("currency")}>
                {!currencies?.some((item) => item.code === currency) && <option value={currency}>{currency}</option>}
                {currencies?.map((item) => (
                  <option key={item.code} value={item.code}>
                    {item.code} - {currencyName(item.code, item.name)}
                  </option>
                ))}
              </Select>
            )}
          </Field>
        </div>
        {type === String(WalletType.Bank) && (
          <Field label={t("Ngân hàng", "Bank")}>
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
            <AmountField control={control} name="creditLimit" label={t("Hạn mức", "Limit")} currency={currency} error={errors.creditLimit?.message} />
            <div className="grid gap-4 sm:grid-cols-2">
              {([["statementDay", t("Ngày sao kê", "Statement day")], ["paymentDueDay", t("Ngày trả nợ", "Payment due day")]] as const).map(([name, label]) => (
                <Field key={name} label={label}>
                  {(props) => (
                    <Select {...props} {...register(name)}>
                      <option value="0">{t("Chưa đặt", "Not set")}</option>
                      {DAYS.map((day) => (
                        <option key={day} value={day}>{t(`Ngày ${day} hằng tháng`, en`Day ${day} of each month`)}</option>
                      ))}
                    </Select>
                  )}
                </Field>
              ))}
            </div>
            <p className="text-xs text-muted">
              {t("Mỗi khoản chi bằng thẻ làm số nợ tăng lên, chuyển tiền từ ví khác vào thẻ là trả nợ.", "Spending on the card increases the debt. Transferring money into it from another wallet pays it back.")}
            </p>
          </>
        )}
        {savings && (
          <>
            <div className="grid gap-4 sm:grid-cols-2">
              <AmountField control={control} name="targetAmount" label={t("Mục tiêu", "Goal")} currency={currency} error={errors.targetAmount?.message} />
              <Field label={t("Ngày kết thúc", "End date")}>{(props) => <Input type="date" {...props} {...register("targetDate")} />}</Field>
            </div>
            <p className="text-xs text-muted">{t("Bỏ tiền vào ví này là mục tiêu tự tăng. Để trống nếu không đặt mục tiêu.", "Put money in this wallet and the goal grows by itself. Leave empty for no goal.")}</p>
          </>
        )}
        <Field label={t("Ghi chú", "Note")} error={errors.note?.message}>
          {(props) => <Input {...props} {...register("note")} />}
        </Field>
        <Toggle label={t("Không tính vào tổng", "Leave out of the total")} hint={t("Loại trừ ví này khỏi tổng số dư", "Exclude this wallet from the total balance")} {...register("excludeFromTotal")} />
        {existing && (
          <Toggle
            label={t("Lưu trữ ví", "Archive wallet")}
            hint={t("Không ghi thêm giao dịch và không tính vào tổng, giao dịch cũ vẫn giữ. Giao dịch định kỳ của ví sẽ tắt.", "No new transactions and not counted in the total. Existing transactions are kept. Its recurring transactions will be turned off.")}
            {...register("archived")}
          />
        )}
      </FormLayout>
    </FormDialog>
  )
}
