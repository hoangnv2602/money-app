"use client"

import { ArrowDownLeft, ArrowUpRight, CalendarDays, ListChecks, Search } from "lucide-react"
import Link from "next/link"
import { useState, type ReactNode } from "react"
import { useWallets } from "@/modules/wallets"
import { MonthNav, useUrlFilters } from "@/shared/components/MonthNav"
import { PageHeader } from "@/shared/components/PageHeader"
import { Card, CardTitle, Empty, QueryView } from "@/shared/components/states"
import { Button } from "@/shared/ui/button"
import { Select } from "@/shared/ui/field"
import { formatMoney, formatSigned } from "@/shared/utils/money"
import { monthKey, monthSpan } from "@/shared/utils/month"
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
    { label: "Chuyển đến", amount: totals.totalTransferIn, incoming: true },
    { label: "Chuyển đi", amount: totals.totalTransferOut, incoming: false },
    { label: "Điều chỉnh tăng", amount: totals.totalAdjustmentIncrease, incoming: true },
    { label: "Điều chỉnh giảm", amount: totals.totalAdjustmentDecrease, incoming: false },
    { label: "Thu không tính vào báo cáo", amount: totals.totalExcludedIncome, incoming: true },
    { label: "Chi không tính vào báo cáo", amount: totals.totalExcludedExpense, incoming: false },
  ].filter((line) => line.amount > 0)

  return (
    <dl className="flex flex-col gap-3">
      <Line label="Tiền vào" value={formatMoney(totals.totalIncome, currency)} tone="text-income" icon={<ArrowDownLeft aria-hidden className="size-4 text-income" />} />
      <Line label="Tiền ra" value={formatMoney(totals.totalExpense, currency)} tone="text-expense" icon={<ArrowUpRight aria-hidden className="size-4 text-expense" />} />
      <div className="border-t pt-3">
        <Line label="Chênh lệch" value={formatSigned(totals.netAmount, currency, totals.netAmount > 0)} />
      </div>
      {lines.map((line) => (
        <Line key={line.label} label={line.label} value={formatSigned(line.amount, currency, line.incoming)} tone="text-muted" />
      ))}
      {mixed && <p className="text-xs text-muted">Chỉ tính giao dịch bằng {currency}. Chọn từng ví để xem loại tiền khác.</p>}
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
      <PageHeader title="Sổ giao dịch">
        <Select
          aria-label="Lọc theo ví"
          className="w-auto max-w-56"
          value={walletId ?? ""}
          onChange={(event) => set({ walletId: event.target.value || null, page: null })}
        >
          <option value="">Tất cả ví của tôi</option>
          {wallets?.map((wallet) => (
            <option key={wallet.id} value={wallet.id}>
              {wallet.name}
            </option>
          ))}
        </Select>
        <IconLink href={`/transactions/search${walletId ? `?walletId=${walletId}` : ""}`} label="Tìm giao dịch">
          <Search className="size-4" />
        </IconLink>
        <IconLink href={`/transactions/calendar?month=${monthKey(month)}${walletId ? `&walletId=${walletId}` : ""}`} label="Xem theo lịch">
          <CalendarDays className="size-4" />
        </IconLink>
        <button
          type="button"
          aria-label="Chọn nhiều giao dịch"
          title="Chọn nhiều giao dịch"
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
                  <Empty action={<Button onClick={() => openNew({ walletId })}>Thêm giao dịch</Button>}>
                    Chưa có giao dịch nào trong tháng {month.month}/{month.year}.
                  </Empty>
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
            Tháng {month.month}/{month.year}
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
