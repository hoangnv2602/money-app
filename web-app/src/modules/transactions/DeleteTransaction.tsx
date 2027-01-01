"use client"

import { DeleteButton } from "@/shared/components/FormDialog"
import { t } from "@/shared/lib/i18n"
import { useDeleteTransaction, type Transaction } from "./transactions.api"

export function DeleteTransaction({ tx, onDone }: { tx: Transaction; onDone: () => void }) {
  return (
    <DeleteButton
      question={t(`${tx.isTransfer ? "Xoá cả hai vế của lần chuyển tiền này?" : "Xoá giao dịch này?"} Số dư ví sẽ tính lại.`, `${tx.isTransfer ? "Delete both sides of this transfer?" : "Delete this transaction?"} Wallet balances will be recalculated.`)}
      done={t("Đã xoá giao dịch.", "Transaction deleted.")}
      remove={useDeleteTransaction(tx.id)}
      onDone={onDone}
    />
  )
}
