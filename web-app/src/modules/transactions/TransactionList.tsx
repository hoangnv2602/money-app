"use client"

import { ArrowLeftRight, Check, Scale } from "lucide-react"
import { CategoryIcon } from "@/modules/categories"
import { LOCALE, monthName, t } from "@/shared/lib/i18n"
import { isIncoming } from "@/shared/lib/transactionType"
import { cn } from "@/shared/utils/cn"
import { formatSigned } from "@/shared/utils/money"
import { dayKey, shortDay } from "@/shared/utils/month"
import { useWallets } from "@/modules/wallets"
import { canChange, useTransactionDialog } from "./TransactionDialog"
import { subtitleOf, titleOf, type Transaction } from "./transactions.api"

const weekday = new Intl.DateTimeFormat(LOCALE, { weekday: "long" })

/** Đang chọn nhiều khoản: bấm một dòng là chọn nó thay vì mở ra. */
export interface Selection {
  ids: Set<string>
  toggle: (tx: Transaction) => void
}

export function TransactionRow({ tx, showDate = false, selection }: { tx: Transaction; showDate?: boolean; selection?: Selection }) {
  const { openTransaction } = useTransactionDialog()
  const { data: wallets } = useWallets()
  // Loại tiền nằm ở ví. Chưa tải xong ví thì để trống chứ không đoán là VND.
  const wallet = wallets?.find((item) => item.id === tx.walletId)
  const currency = wallet?.currency
  const locked = !!selection && !(wallet && canChange(tx, wallet))
  const selected = selection?.ids.has(tx.id)
  const incoming = isIncoming(tx.transactionType)
  const neutral = tx.isTransfer || tx.isAdjustment
  const Neutral = tx.isTransfer ? ArrowLeftRight : Scale

  return (
    <button
      type="button"
      onClick={() => (selection ? selection.toggle(tx) : openTransaction(tx))}
      disabled={locked}
      aria-pressed={selection && selected}
      className={cn("flex w-full items-center gap-3 rounded-xl px-3 py-2.5 text-left hover:bg-subtle disabled:opacity-50", selected && "bg-primary/10")}
    >
      {selection && (
        <span aria-hidden className={cn("grid size-5 shrink-0 place-items-center rounded-md border", selected && "border-primary bg-primary text-white")}>
          {selected && <Check className="size-3.5" />}
        </span>
      )}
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
          {[showDate && shortDay(dayKey(new Date(tx.transactionDate))), subtitleOf(tx)].filter(Boolean).join(" • ")}
        </span>
      </span>
      <span className={cn("shrink-0 text-sm font-bold", neutral ? "text-muted" : incoming ? "text-income" : "text-expense")}>
        {currency ? formatSigned(tx.amount, currency, incoming) : "…"}
      </span>
    </button>
  )
}

/** Gom theo ngày. Không ghi tổng từng ngày: một ngày có thể nằm vắt qua hai trang, và có thể có hai loại tiền. */
export function TransactionList({ items, selection }: { items: Transaction[]; selection?: Selection }) {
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
                <span className="block">{t(`Tháng ${date.getMonth() + 1} ${date.getFullYear()}`, `${monthName(date.getMonth() + 1)} ${date.getFullYear()}`)}</span>
              </span>
            </h3>
            {transactions.map((tx) => (
              <TransactionRow key={tx.id} tx={tx} selection={selection} />
            ))}
          </section>
        )
      })}
    </div>
  )
}
