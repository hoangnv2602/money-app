"use client"

import { createContext, useCallback, useContext, useMemo, useRef, useState, type ReactNode } from "react"
import { useCategories } from "@/modules/categories"
import { canWrite, isShared, useWallets, type Wallet } from "@/modules/wallets"
import { LoadError, Skeleton } from "@/shared/components/states"
import { Button } from "@/shared/ui/button"
import { Dialog } from "@/shared/ui/dialog"
import { formatSigned } from "@/shared/utils/money"
import { DeleteButton } from "./DeleteButton"
import { TransactionFormBody } from "./TransactionFormBody"
import { isIncoming, subtitleOf, titleOf, type Transaction } from "./transactions.api"

interface DialogApi {
  openNew: (walletId?: string | null) => void
  openTransaction: (tx: Transaction) => void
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
          <DeleteButton tx={tx} onDone={onDone} />
        </footer>
      )}
    </>
  )
}

type Target = { key: number; tx?: Transaction; walletId?: string | null }

export function TransactionDialogProvider({ children }: { children: ReactNode }) {
  const [target, setTarget] = useState<Target | null>(null)
  const [askDiscard, setAskDiscard] = useState(false)
  const dirty = useRef(false)
  const walletQuery = useWallets()
  const categoryQuery = useCategories()

  const open = useCallback((next: Omit<Target, "key">) => {
    dirty.current = false
    setAskDiscard(false)
    setTarget({ key: Date.now(), ...next })
  }, [])
  const api = useMemo<DialogApi>(
    () => ({ openNew: (walletId) => open({ walletId }), openTransaction: (tx) => open({ tx }) }),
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
      <Dialog
        open={target !== null}
        onClose={() => (dirty.current ? setAskDiscard(true) : close())}
        title={!tx ? "Thêm giao dịch" : readOnly ? titleOf(tx) : "Sửa giao dịch"}
      >
        {askDiscard && (
          <div role="alert" className="flex flex-wrap items-center gap-2 border-b bg-subtle px-5 py-3 text-sm">
            <span className="flex-1">Bỏ những gì đang nhập?</span>
            <Button variant="outline" onClick={() => setAskDiscard(false)}>
              Nhập tiếp
            </Button>
            <Button variant="danger" onClick={close}>
              Bỏ
            </Button>
          </div>
        )}
        {target && wallets && categories ? (
          readOnly && tx && wallet ? (
            <Detail tx={tx} wallet={wallet} onDone={close} />
          ) : (
            <TransactionFormBody
              key={target.key}
              existing={tx}
              wallets={wallets}
              categories={categories}
              defaultWalletId={target.walletId}
              onDirtyChange={(value) => {
                dirty.current = value
              }}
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
      </Dialog>
    </Context>
  )
}
