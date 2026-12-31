"use client"

import { createContext, useCallback, useContext, useMemo, useState, type ReactNode } from "react"
import { useCategories } from "@/modules/categories"
import { canWrite, isShared, useWallets, type Wallet } from "@/modules/wallets"
import { LoadError, Skeleton } from "@/shared/components/states"
import { FormDialog } from "@/shared/components/FormDialog"
import { isIncoming } from "@/shared/lib/transactionType"
import { formatSigned } from "@/shared/utils/money"
import { DeleteTransaction } from "./DeleteTransaction"
import { TransactionFormBody } from "./TransactionFormBody"
import { TransactionPhotos } from "./TransactionPhotos"
import { subtitleOf, titleOf, type BillToPay, type Transaction } from "./transactions.api"

interface DialogApi {
  openNew: (walletId?: string | null) => void
  openTransaction: (tx: Transaction) => void
  /** Trả hoá đơn: form thêm giao dịch điền sẵn. */
  openBill: (bill: BillToPay) => void
}

const Context = createContext<DialogApi | null>(null)

export function useTransactionDialog(): DialogApi {
  const api = useContext(Context)
  if (!api) throw new Error("Thiếu TransactionDialogProvider")
  return api
}

/** Trong ví người khác chia sẻ thì chỉ động được vào khoản do chính mình ghi. */
const canChange = (tx: Transaction, wallet: Wallet) => canWrite(wallet) && (!isShared(wallet) || !tx.createdByName)

const dateFormat = new Intl.DateTimeFormat("vi-VN", { dateStyle: "full", timeStyle: "short" })

function Detail({ tx, wallet, onDone }: { tx: Transaction; wallet: Wallet; onDone: () => void }) {
  const changeable = canChange(tx, wallet)
  return (
    <>
      <div className="flex flex-col gap-2 p-5 text-sm">
        <p className="text-2xl font-bold">{formatSigned(tx.amount, wallet.currency, isIncoming(tx.transactionType))}</p>
        <p>{subtitleOf(tx)}</p>
        <p className="text-muted">{dateFormat.format(new Date(tx.transactionDate))}</p>
        <TransactionPhotos tx={tx} />
        <p className="mt-2 text-xs text-muted">
          {!changeable
            ? "Bạn chỉ xem được giao dịch này."
            : tx.isTransfer
              ? "Lần chuyển tiền gồm hai vế nên không sửa riêng được. Muốn đổi thì xoá rồi tạo lại."
              : "Khoản điều chỉnh số dư chỉ sửa được trên app điện thoại."}
        </p>
      </div>
      {changeable && (
        <footer className="border-t p-4">
          <DeleteTransaction tx={tx} onDone={onDone} />
        </footer>
      )}
    </>
  )
}

type Target = { key: number; tx?: Transaction; bill?: BillToPay; walletId?: string | null }

export function TransactionDialogProvider({ children }: { children: ReactNode }) {
  const [target, setTarget] = useState<Target | null>(null)
  const walletQuery = useWallets()
  const categoryQuery = useCategories()

  const open = useCallback((next: Omit<Target, "key">) => {
    setTarget({ key: Date.now(), ...next })
  }, [])
  const api = useMemo<DialogApi>(
    () => ({
      openNew: (walletId) => open({ walletId }),
      openTransaction: (tx) => open({ tx }),
      openBill: (bill) => open({ bill }),
    }),
    [open],
  )
  const close = () => setTarget(null)

  const wallets = walletQuery.data
  const categories = categoryQuery.data
  const tx = target?.tx
  const wallet = wallets?.find((item) => item.id === tx?.walletId)
  const readOnly = !!tx && !!wallet && (tx.isTransfer || tx.isAdjustment || !canChange(tx, wallet))

  return (
    <Context value={api}>
      {children}
      {target && (
        <FormDialog key={target.key} onClose={close} title={target.bill ? "Trả hoá đơn" : !tx ? "Thêm giao dịch" : readOnly ? titleOf(tx) : "Sửa giao dịch"}>
        {wallets && categories ? (
          readOnly && tx && wallet ? (
            <Detail tx={tx} wallet={wallet} onDone={close} />
          ) : (
            <TransactionFormBody
              existing={tx}
              bill={target.bill}
              wallets={wallets}
              categories={categories}
              defaultWalletId={target.walletId}
              onDone={close}
            />
          )
        ) : (
          <div className="p-5">
            {(walletQuery.error ?? categoryQuery.error) ? (
              <LoadError
                error={walletQuery.error ?? categoryQuery.error}
                onRetry={() => {
                  void walletQuery.refetch()
                  void categoryQuery.refetch()
                }}
              />
            ) : (
              <Skeleton />
            )}
          </div>
        )}
        </FormDialog>
      )}
    </Context>
  )
}
