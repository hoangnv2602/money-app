"use client"

import { useQuery } from "@tanstack/react-query"
import Link from "next/link"
import { BankWaiting } from "@/modules/bank"
import { BillsDue } from "@/modules/recurring"
import { BudgetRow, useBudgets } from "@/modules/budgets"
import { CategoryIcon, categoryLook, useCategories } from "@/modules/categories"
import { Invitations } from "@/modules/sharing"
import { TransactionRow, type Transaction } from "@/modules/transactions"
import { isShared, TotalBalance, useWallets, WalletIcon } from "@/modules/wallets"
import { en, t } from "@/shared/lib/i18n"
import { guessCurrency } from "@/shared/utils/currency"
import { MonthNav, useUrlFilters } from "@/shared/components/MonthNav"
import { PageHeader } from "@/shared/components/PageHeader"
import { Card, Empty, ProgressBar, QueryView, Section } from "@/shared/components/states"
import { http } from "@/shared/lib/http"
import { withQuery } from "@/shared/lib/query"
import { formatMoney, formatSigned } from "@/shared/utils/money"
import { type Month, monthKey, monthLabel } from "@/shared/utils/month"
import { systemName } from "@/shared/utils/systemNames"

interface Overview {
  month: number
  year: number
  currency: string
  totalIncome: number
  totalExpense: number
  netAmount: number
  previousMonthExpense: number
  averageDailyExpense: number
  topSpending: {
    categoryId: string
    categoryName: string
    categoryIcon?: string | null
    categoryColor?: string | null
    amount: number
    percent: number
  }[]
  recentTransactions: Transaction[]
}

const useOverview = ({ year, month, startDay }: Month) =>
  useQuery({
    queryKey: ["overview", year, month, startDay],
    queryFn: () => http.get<Overview>(withQuery("/transactions/overview", { year, month, monthStartDay: startDay })),
  })

const More = ({ href, children }: { href: string; children: string }) => (
  <Link href={href} className="rounded-lg bg-primary/10 px-3 py-1.5 text-sm font-medium text-primary hover:bg-primary/20">
    {children}
  </Link>
)

const Row = ({ label, value, tone }: { label: string; value: string; tone?: string }) => (
  <div className="flex flex-wrap items-baseline justify-between gap-x-3">
    <dt className="text-sm text-muted">{label}</dt>
    <dd className={`font-bold ${tone ?? ""}`}>{value}</dd>
  </div>
)

function WalletsSection() {
  const query = useWallets()
  return (
    <Section title={t("Ví của tôi", "My wallets")} action={<More href="/wallets">{t("Xem tất cả", "See all")}</More>}>
      <QueryView query={query} rows={2}>
        {(wallets) => (
          <ul className="grid grid-cols-[repeat(auto-fill,minmax(9.5rem,1fr))] gap-3">
            {wallets
              .filter((wallet) => wallet.isActive && !isShared(wallet))
              .map((wallet) => (
                <li key={wallet.id}>
                  <Link
                    href={`/transactions?walletId=${wallet.id}`}
                    className="flex h-full flex-col rounded-xl bg-card p-3 shadow-card transition hover:ring-2 hover:ring-primary/40"
                  >
                    <WalletIcon wallet={wallet} />
                    <span className="mt-2.5 truncate text-xs text-muted">{wallet.name}</span>
                    <span className="text-sm font-bold wrap-anywhere">{formatMoney(wallet.balance, wallet.currency)}</span>
                  </Link>
                </li>
              ))}
          </ul>
        )}
      </QueryView>
    </Section>
  )
}

function BudgetsSection({ month }: { month: Month }) {
  const query = useBudgets(month)
  const { data: categories } = useCategories()
  return (
    <Section title={t("Ngân sách gần hết nhất", "Budgets closest to their limit")} action={<More href={`/budgets?month=${monthKey(month)}`}>{t("Xem tất cả", "See all")}</More>}>
      <Card>
        <QueryView query={query}>
          {(budgets) =>
            budgets.length === 0 ? (
              <Empty>{t("Chưa đặt ngân sách nào cho tháng này.", "No budgets set for this month.")}</Empty>
            ) : (
              <ul className="flex flex-col gap-5">
                {[...budgets]
                  .sort((a, b) => b.usagePercent - a.usagePercent)
                  .slice(0, 3)
                  .map((budget) => (
                    <li key={budget.id}>
                      <BudgetRow budget={budget} category={categories?.find((c) => c.id === budget.categoryId)} />
                    </li>
                  ))}
              </ul>
            )
          }
        </QueryView>
      </Card>
    </Section>
  )
}

export function OverviewPage() {
  const { month, set } = useUrlFilters()
  const overview = useOverview(month)
  const { data: wallets } = useWallets()
  // Chưa có ví nào thì server không biết người dùng ở đâu và trả VND.
  const query =
    overview.data && wallets?.length === 0
      ? { ...overview, data: { ...overview.data, currency: guessCurrency() } }
      : overview

  return (
    <>
      <PageHeader title={t("Tổng quan", "Overview")}>
        <MonthNav month={month} onChange={(key) => set({ month: key })} />
      </PageHeader>
      <div className="grid items-start gap-6 xl:grid-cols-[minmax(0,1fr)_24rem]">
        <div className="flex min-w-0 flex-col gap-6">
          <TotalBalance />
          <Invitations />
          <BillsDue />
          <BankWaiting />
          <WalletsSection />

          <Section title={t("Chi tiêu nhiều nhất", "Top spending")} action={<More href={`/reports?month=${monthKey(month)}`}>{t("Xem báo cáo", "See reports")}</More>}>
            <Card>
              <QueryView query={query}>
                {(data) =>
                  data.topSpending.length === 0 ? (
                    <Empty>{t("Chưa có khoản chi nào trong tháng này.", "No spending this month yet.")}</Empty>
                  ) : (
                    <ul className="flex flex-col gap-4">
                      {data.topSpending.map((item) => (
                        <li key={item.categoryId} className="flex items-center gap-3">
                          <CategoryIcon icon={item.categoryIcon} name={item.categoryName} color={item.categoryColor} />
                          <div className="flex min-w-0 flex-1 flex-col gap-1.5">
                            <span className="truncate text-sm font-medium">{systemName(item.categoryName)}</span>
                            <ProgressBar
                              percent={item.percent}
                              color={categoryLook(item.categoryName, item.categoryIcon, item.categoryColor).color}
                              label={t(`Tỉ lệ chi của ${item.categoryName}`, en`${systemName(item.categoryName)} share of spending`)}
                            />
                          </div>
                          <div className="min-w-24 text-end">
                            <p className="text-sm font-bold">{formatMoney(item.amount, data.currency)}</p>
                            <p className="text-xs text-muted">{Math.round(item.percent)}%</p>
                          </div>
                        </li>
                      ))}
                    </ul>
                  )
                }
              </QueryView>
            </Card>
          </Section>

          <Section title={t("Giao dịch gần đây", "Recent transactions")} action={<More href="/transactions">{t("Xem tất cả", "See all")}</More>}>
            <Card className="p-2">
              <QueryView query={query}>
                {(data) =>
                  data.recentTransactions.length === 0 ? (
                    <Empty>{t("Chưa có giao dịch nào.", "No transactions yet.")}</Empty>
                  ) : (
                    data.recentTransactions.map((tx) => <TransactionRow key={tx.id} tx={tx} showDate />)
                  )
                }
              </QueryView>
            </Card>
          </Section>
        </div>
        <div className="flex min-w-0 flex-col gap-6">
          <Section title={t(`Tháng ${month.month}/${month.year}`, en`${monthLabel(month)}`)}>
            <Card>
              <QueryView query={query} rows={2}>
                {(data) => (
                  <dl className="flex flex-col gap-2.5">
                    <Row label={t("Tiền vào", "Money in")} value={formatMoney(data.totalIncome, data.currency)} tone="text-income" />
                    <Row label={t("Tiền ra", "Money out")} value={formatMoney(data.totalExpense, data.currency)} tone="text-expense" />
                    <div className="border-t pt-2.5">
                      <Row label={t("Chênh lệch", "Net")} value={formatSigned(data.netAmount, data.currency, data.netAmount > 0)} />
                    </div>
                    <Row label={t("Tháng trước chi", "Spent last month")} value={formatMoney(data.previousMonthExpense, data.currency)} tone="text-muted" />
                  </dl>
                )}
              </QueryView>
            </Card>
          </Section>
          <BudgetsSection month={month} />
        </div>
      </div>
    </>
  )
}
