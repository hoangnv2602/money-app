"use client"

import { ArrowDownLeft, ArrowUpRight, CalendarDays, ListChecks, Search } from "lucide-react"
import Link from "next/link"
import { useState, type ReactNode } from "react"
import { useWallets } from "@/modules/wallets"
import { MonthNav, useUrlFilters } from "@/shared/components/MonthNav"
import { PageHeader } from "@/shared/components/PageHeader"
import { Card, CardTitle, Empty, QueryView } from "@/shared/components/states"
import { en, t } from "@/shared/lib/i18n"
import { Button } from "@/shared/ui/button"
import { Select } from "@/shared/ui/field"
import { formatMoney, formatSigned } from "@/shared/utils/money"
import { monthKey, monthLabel, monthSpan } from "@/shared/utils/month"
import { Pager } from "./Pager"
import { useTransactionDialog } from "./TransactionDialog"
import { SelectionBar } from "./SelectionBar"
import { TransactionList } from "./TransactionList"
import { TransferButton } from "./TransferButton"
import { useTotals, useTransactions, type Transaction, type TransactionTotals } from "./transactions.api"

const Line = ({ label, value, tone, icon }: { label: string; value: string; tone?: string; icon?: ReactNode }) => (
  <div className="flex flex-wrap justify-between gap-x-3 text-sm">
    <dt className="flex items-center gap-1.5 text-muted">
      {icon}
      {label}
    </dt>
    <dd className={`font-bold ${tone ?? ""}`}>{value}</dd>
  </div>
)

const IconLink = ({ href, label, children }: { href: string; label: string; children: ReactNode }) => (
  <Link href={href} aria-label={label} title={label} className="grid size-11 place-items-center rounded-xl bg-card shadow-card hover:bg-subtle">
    {children}
  </Link>
)

/** Chuyển ví và điều chỉnh không phải thu chi, nhưng danh sách có hiện nên phần tổng phải giải thích được. */
function Totals({ totals, mixed }: { totals: TransactionTotals; mixed: boolean }) {
  const { currency } = totals
  const lines = [
    { label: t("Chuyển đến", "Transfers in"), amount: totals.totalTransferIn, incoming: true },
    { label: t("Chuyển đi", "Transfer out"), amount: totals.totalTransferOut, incoming: false },
    { label: t("Điều chỉnh tăng", "Adjusted up"), amount: totals.totalAdjustmentIncrease, incoming: true },
    { label: t("Điều chỉnh giảm", "Adjusted down"), amount: totals.totalAdjustmentDecrease, incoming: false },
    { label: t("Thu không tính vào báo cáo", "Income left out of reports"), amount: totals.totalExcludedIncome, incoming: true },
    { label: t("Chi không tính vào báo cáo", "Spending left out of reports"), amount: totals.totalExcludedExpense, incoming: false },
  ].filter((line) => line.amount > 0)

  return (
    <dl className="flex flex-col gap-3">
      <Line label={t("Tiền vào", "Money in")} value={formatMoney(totals.totalIncome, currency)} tone="text-income" icon={<ArrowDownLeft aria-hidden className="size-4 text-income" />} />
      <Line label={t("Tiền ra", "Money out")} value={formatMoney(totals.totalExpense, currency)} tone="text-expense" icon={<ArrowUpRight aria-hidden className="size-4 text-expense" />} />
      <div className="border-t pt-3">
        <Line label={t("Chênh lệch", "Net")} value={formatSigned(totals.netAmount, currency, totals.netAmount > 0)} />
      </div>
      {lines.map((line) => (
        <Line key={line.label} label={line.label} value={formatSigned(line.amount, currency, line.incoming)} tone="text-muted" />
      ))}
      {mixed && <p className="text-xs text-muted">{t(`Chỉ tính giao dịch bằng ${currency}. Chọn từng ví để xem loại tiền khác.`, en`Only ${currency} transactions are counted. Choose a single wallet to see other currencies.`)}</p>}
    </dl>
  )
}

export function TransactionsPage() {
  const { params, month, set } = useUrlFilters()
  const walletId = params.get("walletId")
  const page = Math.max(1, Number(params.get("page")) || 1)

  const { openNew } = useTransactionDialog()
  const { data: wallets } = useWallets()
  const query = useTransactions(month, walletId, page)
  const totals = useTotals(month, walletId)

  const [selected, setSelected] = useState<Set<string> | null>(null)
  const toggle = ({ id }: Transaction) =>
    setSelected((current) => {
      const next = new Set(current)
      if (!next.delete(id)) next.add(id)
      return next
    })
  // Đổi tháng, ví hay trang thì khoản đã chọn không còn trên màn hình; xoá thứ không nhìn thấy là nguy hiểm.
  const visible = selected && (query.data?.items ?? []).filter((tx) => selected.has(tx.id)).map((tx) => tx.id)

  const mixed = !walletId && !!totals.data && !!wallets?.some((w) => w.sharePermission == null && w.currency !== totals.data.currency)

  return (
    <>
      <PageHeader title={t("Sổ giao dịch", "Transactions")}>
        <Select
          aria-label={t("Lọc theo ví", "Filter by wallet")}
          className="w-auto max-w-56"
          value={walletId ?? ""}
          onChange={(event) => set({ walletId: event.target.value || null, page: null })}
        >
          <option value="">{t("Tất cả ví của tôi", "All my wallets")}</option>
          {wallets?.map((wallet) => (
            <option key={wallet.id} value={wallet.id}>
              {wallet.name}
            </option>
          ))}
        </Select>
        <IconLink href={`/transactions/search${walletId ? `?walletId=${walletId}` : ""}`} label={t("Tìm giao dịch", "Search transactions")}>
          <Search className="size-4" />
        </IconLink>
        <IconLink href={`/transactions/calendar?month=${monthKey(month)}${walletId ? `&walletId=${walletId}` : ""}`} label={t("Xem theo lịch", "View calendar")}>
          <CalendarDays className="size-4" />
        </IconLink>
        <button
          type="button"
          aria-label={t("Chọn nhiều giao dịch", "Select several transactions")}
          title={t("Chọn nhiều giao dịch", "Select several transactions")}
          aria-pressed={!!selected}
          onClick={() => setSelected(selected ? null : new Set())}
          className="grid size-11 place-items-center rounded-xl bg-card shadow-card hover:bg-subtle aria-pressed:bg-primary aria-pressed:text-white"
        >
          <ListChecks className="size-4" />
        </button>
        <TransferButton fromWalletId={walletId} />
        <MonthNav month={month} onChange={(key) => set({ month: key, page: null })} />
      </PageHeader>

      <div className="grid items-start gap-6 lg:grid-cols-[minmax(0,1fr)_20rem]">
        <div className="min-w-0 lg:order-first">
          <QueryView query={query} rows={8}>
            {({ items, total }) =>
              total === 0 ? (
                <Card>
                  <Empty action={<Button onClick={() => openNew({ walletId })}>{t("Thêm giao dịch", "Add transaction")}</Button>}>{t(`Chưa có giao dịch nào trong tháng ${month.month}/${month.year}.`, en`No transactions in ${monthLabel(month)}.`)}</Empty>
                </Card>
              ) : (
                <>
                  {visible && <SelectionBar ids={visible} onDone={() => setSelected(null)} />}
                  <TransactionList items={items} selection={visible ? { ids: new Set(visible), toggle } : undefined} />
                  <Pager page={page} total={total} onChange={(next) => set({ page: String(next) })} />
                </>
              )
            }
          </QueryView>
        </div>
        <Card className="order-first lg:sticky lg:top-8">
          <CardTitle>
            {monthLabel(month)}
            {monthSpan(month) && <span className="font-normal text-muted"> ({monthSpan(month)})</span>}
          </CardTitle>
          <QueryView query={totals} rows={2}>
            {(data) => <Totals totals={data} mixed={mixed} />}
          </QueryView>
        </Card>
      </div>
    </>
  )
}
