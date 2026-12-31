"use client"

import { DeleteButton } from "@/shared/components/FormDialog"
import { useDeleteTransaction, type Transaction } from "./transactions.api"

export function DeleteTransaction({ tx, onDone }: { tx: Transaction; onDone: () => void }) {
  return (
    <DeleteButton
      question={`${tx.isTransfer ? "Xoá cả hai vế của lần chuyển tiền này?" : "Xoá giao dịch này?"} Số dư ví sẽ tính lại.`}
      done="Đã xoá giao dịch."
      remove={useDeleteTransaction(tx.id)}
      onDone={onDone}
    />
  )
}
