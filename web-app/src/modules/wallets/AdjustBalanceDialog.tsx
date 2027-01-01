"use client"

import { useState } from "react"
import { toast } from "sonner"
import { AmountInput } from "@/shared/components/AmountInput"
import { FormDialog, FormLayout } from "@/shared/components/FormDialog"
import { http } from "@/shared/lib/http"
import { t } from "@/shared/lib/i18n"
import { TransactionType } from "@/shared/lib/transactionType"
import { useWrite } from "@/shared/lib/useWrite"
import { Field, Input } from "@/shared/ui/field"
import { Segmented } from "@/shared/ui/segmented"
import { formatMoney, formatSigned } from "@/shared/utils/money"
import { WalletType, type Wallet } from "./wallets.api"

const SIGNS = [
  { value: "debt", label: t("Đang nợ", "Owed") },
  { value: "credit", label: t("Còn dư", "In credit") },
]

/** Số dư không có cột riêng, nên sửa số dư là ghi thêm một giao dịch bằng đúng phần lệch. */
export function AdjustBalanceDialog({ wallet, onClose }: { wallet: Wallet; onClose: () => void }) {
  const isCredit = wallet.walletType === WalletType.Credit
  const [newId] = useState(() => crypto.randomUUID())
  const [amount, setAmount] = useState("")
  const [note, setNote] = useState("")
  const [sign, setSign] = useState(wallet.balance > 0 || !isCredit ? "credit" : "debt")
  const save = useWrite((change: number) =>
    http.post("/transactions", {
      id: newId,
      walletId: wallet.id,
      description: t("Điều chỉnh số dư", "Balance adjustment"),
      amount: Math.abs(change),
      transactionType: change > 0 ? TransactionType.AdjustmentIncrease : TransactionType.AdjustmentDecrease,
      transactionDate: new Date().toISOString(),
      note: note.trim() || undefined,
    }),
  )

  const actual = (sign === "debt" ? -1 : 1) * Number(amount)
  // Trừ theo phần trăm đơn vị: 12,3 - 12,1 bằng số lẻ của máy ra 0,2000000000000011.
  const change = amount === "" ? 0 : (Math.round(actual * 100) - Math.round(wallet.balance * 100)) / 100

  return (
    <FormDialog title={t(`Điều chỉnh số dư ${wallet.name}`, `Adjust ${wallet.name} balance`)} onClose={onClose}>
      <FormLayout
        error={save.error}
        pending={save.isPending}
        disabled={change === 0}
        onSubmit={(event) => {
          event.preventDefault()
          save.mutate(change, {
            onSuccess: () => {
              toast.success(t("Đã điều chỉnh số dư.", "Balance adjusted."))
              onClose()
            },
          })
        }}
      >
        <p className="text-sm text-muted">
          {t("Số dư đang ghi: ", "Recorded balance: ")}<span className="font-bold text-foreground">{formatMoney(wallet.balance, wallet.currency)}</span>
        </p>
        {isCredit && <Segmented label={t("Thẻ đang nợ hay còn dư", "Card is owed or in credit")} options={SIGNS} value={sign} onSelect={setSign} />}
        <Field label={t(`Số dư thực tế (${wallet.currency === "VND" ? "đ" : wallet.currency})`, `Actual balance (${wallet.currency === "VND" ? "đ" : wallet.currency})`)}>
          {(props) => <AmountInput {...props} autoFocus value={amount} currency={wallet.currency} onChange={setAmount} className="h-14 text-2xl font-bold" />}
        </Field>
        {amount !== "" && (
          <p aria-live="polite" className="text-sm">
            {change === 0 ? t("Số dư đã khớp, không cần điều chỉnh.", "The balance already matches. Nothing to adjust.") : t(`Chênh lệch: ${formatSigned(Math.abs(change), wallet.currency, change > 0)}`, `Difference: ${formatSigned(Math.abs(change), wallet.currency, change > 0)}`)}
          </p>
        )}
        <Field label={t("Ghi chú", "Note")}>{(props) => <Input {...props} maxLength={500} value={note} onChange={(event) => setNote(event.target.value)} />}</Field>
        <p className="text-xs text-muted">{t("Phần chênh lệch được ghi thành một khoản điều chỉnh, không tính là thu hay chi.", "The difference is recorded as an adjustment and doesn't count as income or expense.")}</p>
      </FormLayout>
    </FormDialog>
  )
}
