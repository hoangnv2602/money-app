"use client"

import { DeleteButton } from "@/shared/components/FormDialog"
import { t } from "@/shared/lib/i18n"
import { useDeleteTransaction, type Transaction } from "./transactions.api"

export function DeleteTransaction({ tx, onDone }: { tx: Transaction; onDone: () => void }) {
  return (
    <DeleteButton
      question={`${tx.isTransfer ? t("Xoá cả hai vế của lần chuyển tiền này?", "Delete both sides of this transfer?") : t("Xoá giao dịch này?", "Delete this transaction?")} ${t("Số dư ví sẽ tính lại.", "Wallet balances will be recalculated.")}`}
      done={t("Đã xoá giao dịch.", "Transaction deleted.")}
      remove={useDeleteTransaction(tx.id)}
      onDone={onDone}
    />
  )
}
