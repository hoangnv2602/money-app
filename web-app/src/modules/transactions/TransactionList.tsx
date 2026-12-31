"use client"

import { ArrowLeftRight, Scale } from "lucide-react"
import { CategoryIcon } from "@/modules/categories"
import { isIncoming } from "@/shared/lib/transactionType"
import { cn } from "@/shared/utils/cn"
import { formatSigned } from "@/shared/utils/money"
import { dayKey } from "@/shared/utils/month"
import { useWallets } from "@/modules/wallets"
import { useTransactionDialog } from "./TransactionDialog"
import { subtitleOf, titleOf, type Transaction } from "./transactions.api"

const weekday = new Intl.DateTimeFormat("vi-VN", { weekday: "long" })

export function TransactionRow({ tx, showDate = false }: { tx: Transaction; showDate?: boolean }) {
  const { openTransaction } = useTransactionDialog()
  const { data: wallets } = useWallets()
  // Loại tiền nằm ở ví. Chưa tải xong ví thì để trống chứ không đoán là VND.
  const currency = wallets?.find((wallet) => wallet.id === tx.walletId)?.currency
  const incoming = isIncoming(tx.transactionType)
  const neutral = tx.isTransfer || tx.isAdjustment
  const Neutral = tx.isTransfer ? ArrowLeftRight : Scale

  return (
    <button
      type="button"
      onClick={() => openTransaction(tx)}
      className="flex w-full items-center gap-3 rounded-xl px-3 py-2.5 text-left hover:bg-subtle"
    >
      {neutral ? (
        <span aria-hidden className="grid size-10 shrink-0 place-items-center rounded-xl bg-subtle text-muted">
          <Neutral className="size-5" />
        </span>
      ) : (
        <CategoryIcon icon={tx.categoryIcon} color={tx.categoryColor} />
      )}
      <span className="min-w-0 flex-1">
        <span className="block truncate text-sm font-medium">{titleOf(tx)}</span>
        <span className="block truncate text-xs text-muted">
          {[showDate && dayKey(new Date(tx.transactionDate)).split("-").reverse().slice(0, 2).join("/"), subtitleOf(tx)].filter(Boolean).join(" • ")}
        </span>
      </span>
      <span className={cn("shrink-0 text-sm font-bold", neutral ? "text-muted" : incoming ? "text-income" : "text-expense")}>
        {currency ? formatSigned(tx.amount, currency, incoming) : "…"}
      </span>
    </button>
  )
}

/** Gom theo ngày. Không ghi tổng từng ngày: một ngày có thể nằm vắt qua hai trang, và có thể có hai loại tiền. */
export function TransactionList({ items }: { items: Transaction[] }) {
  const days = Map.groupBy(items, (tx) => dayKey(new Date(tx.transactionDate)))
  return (
    <div className="flex flex-col gap-4">
      {[...days].map(([key, transactions]) => {
        const date = new Date(transactions[0].transactionDate)
        return (
          <section key={key} className="rounded-2xl bg-card p-2 shadow-card">
            <h3 className="flex items-center gap-2 px-3 py-2">
              <span className="min-w-10 text-4xl leading-none font-bold">{date.getDate()}</span>
              <span className="text-xs text-muted">
                <span className="block first-letter:uppercase">{weekday.format(date)}</span>
                <span className="block">
                  Tháng {date.getMonth() + 1} {date.getFullYear()}
                </span>
              </span>
            </h3>
            {transactions.map((tx) => (
              <TransactionRow key={tx.id} tx={tx} />
            ))}
          </section>
        )
      })}
    </div>
  )
}
