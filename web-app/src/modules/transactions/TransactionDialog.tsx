"use client"

import { createContext, useCallback, useContext, useMemo, useState, type ReactNode } from "react"
import { useCategories } from "@/modules/categories"
import { useEvents } from "@/modules/events"
import { canWrite, isShared, useWallets, type Wallet } from "@/modules/wallets"
import { LoadError, Skeleton } from "@/shared/components/states"
import { FormDialog } from "@/shared/components/FormDialog"
import { LOCALE, t } from "@/shared/lib/i18n"
import { isIncoming } from "@/shared/lib/transactionType"
import { formatSigned } from "@/shared/utils/money"
import { DeleteTransaction } from "./DeleteTransaction"
import { TransactionFormBody } from "./TransactionFormBody"
import { TransactionPhotos } from "./TransactionPhotos"
import { subtitleOf, titleOf, type Transaction, type TransactionDraft } from "./transactions.api"

interface DialogApi {
  openNew: (draft?: TransactionDraft) => void
  openTransaction: (tx: Transaction) => void
}

const Context = createContext<DialogApi | null>(null)

export function useTransactionDialog(): DialogApi {
  const api = useContext(Context)
  if (!api) throw new Error("Thiếu TransactionDialogProvider")
  return api
}

/** Trong ví người khác chia sẻ thì chỉ động được vào khoản do chính mình ghi. */
export const canChange = (tx: Transaction, wallet: Wallet) => canWrite(wallet) && (!isShared(wallet) || !tx.createdByName)

const dateFormat = new Intl.DateTimeFormat(LOCALE, { dateStyle: "full", timeStyle: "short" })

function Detail({ tx, wallet, onDone }: { tx: Transaction; wallet: Wallet; onDone: () => void }) {
  const changeable = canChange(tx, wallet)
  return (
    <>
      <div className="flex flex-col gap-2 p-5 text-sm">
        <p className="text-2xl font-bold">{formatSigned(tx.amount, wallet.currency, isIncoming(tx.transactionType))}</p>
        <p>{subtitleOf(tx, wallet.hasOtherRecorders)}</p>
        <p className="text-muted">{dateFormat.format(new Date(tx.transactionDate))}</p>
        <TransactionPhotos tx={tx} />
        <p className="mt-2 text-xs text-muted">
          {!changeable
            ? t("Bạn chỉ xem được giao dịch này.", "You can only view this transaction.")
            : tx.isTransfer
              ? t("Lần chuyển tiền gồm hai vế nên không sửa riêng được. Muốn đổi thì xoá rồi tạo lại.", "A transfer has two sides, so one side can't be edited. To change it, delete it and create it again.")
              : t("Khoản điều chỉnh không sửa được. Muốn đổi thì xoá rồi điều chỉnh lại số dư ở trang Ví.", "Adjustments can't be edited. To change one, delete it and adjust the balance again on the Wallets page.")}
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

type Target = { key: number; tx?: Transaction; draft?: TransactionDraft }

export function TransactionDialogProvider({ children }: { children: ReactNode }) {
  const [target, setTarget] = useState<Target | null>(null)
  const walletQuery = useWallets()
  const categoryQuery = useCategories()
  // Form điền sẵn sự kiện của chế độ du lịch lúc mở, nên phải chờ danh sách sự kiện về.
  const eventsPending = useEvents().isPending

  const open = useCallback((next: Omit<Target, "key">) => {
    setTarget({ key: Date.now(), ...next })
  }, [])
  const api = useMemo<DialogApi>(
    () => ({
      openNew: (draft) => open({ draft }),
      openTransaction: (tx) => open({ tx }),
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
        <FormDialog key={target.key} onClose={close} title={!tx ? (target.draft?.title ?? t("Thêm giao dịch", "Add transaction")) : readOnly ? titleOf(tx) : t("Sửa giao dịch", "Edit transaction")}>
        {wallets && categories && !eventsPending ? (
          readOnly && tx && wallet ? (
            <Detail tx={tx} wallet={wallet} onDone={close} />
          ) : (
            <TransactionFormBody
              existing={tx}
              draft={target.draft}
              wallets={wallets}
              categories={categories}
              onDone={close}
              onCopy={(draft) => open({ draft })}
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
