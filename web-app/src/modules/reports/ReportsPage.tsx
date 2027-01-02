"use client"

import { ArrowLeft } from "lucide-react"
import Link from "next/link"
import { useSearchParams } from "next/navigation"
import { useState } from "react"
import { useCategories } from "@/modules/categories"
import { useWallets } from "@/modules/wallets"
import { useUrlFilters } from "@/shared/components/MonthNav"
import { PageHeader } from "@/shared/components/PageHeader"
import { Card, CardTitle, QueryView, Section } from "@/shared/components/states"
import { en, language, monthName, t } from "@/shared/lib/i18n"
import { isIncoming } from "@/shared/lib/transactionType"
import { Select } from "@/shared/ui/field"
import { Segmented } from "@/shared/ui/segmented"
import { formatAverage, formatMoney, formatSigned } from "@/shared/utils/money"
import { tinyDay } from "@/shared/utils/month"
import { systemName } from "@/shared/utils/systemNames"
import { Breakdown } from "./Breakdown"
import { FlowChart } from "./FlowChart"
import { PeriodPicker } from "./PeriodPicker"
import { customPeriod, reportPeriod, type PeriodUnit, type ReportPeriod } from "./reportPeriod"
import { useCashFlow, useReport, type Report, type ReportScope } from "./reports.api"

const DAY = /^\d{4}-\d{2}-\d{2}$/
const SIDES = [
  { value: "expense", label: t("Khoản chi", "Expense") },
  { value: "income", label: t("Khoản thu", "Income") },
]
const PART_TITLE = { day: t("Theo ngày", "By day"), week: t("Theo tuần", "By week"), month: t("Theo tháng", "By month"), year: t("Theo năm", "By year") }
const AVERAGE_LABEL = {
  day: t("Trung bình mỗi ngày", "Average per day"),
  week: t("Trung bình mỗi tuần", "Average per week"),
  month: t("Trung bình mỗi tháng", "Average per month"),
  quarter: t("Trung bình mỗi quý", "Average per quarter"),
  year: t("Trung bình mỗi năm", "Average per year"),
  custom: t("Trung bình mỗi kỳ", "Average per period"),
}

const Line = ({ label, value, tone }: { label: string; value: string; tone?: string }) => (
  <div className="flex flex-wrap items-baseline justify-between gap-x-3 text-sm">
    <dt className="text-muted">{label}</dt>
    <dd className={`font-bold ${tone ?? ""}`}>{value}</dd>
  </div>
)

function Summary({ report }: { report: Report }) {
  const { currency } = report
  return (
    <dl className="flex flex-col gap-3">
      {report.openingBalance != null && <Line label={t("Số dư đầu kỳ", "Opening balance")} value={formatMoney(report.openingBalance, currency)} />}
      <Line label={t("Tiền vào", "Money in")} value={formatMoney(report.totalIncome, currency)} tone="text-income" />
      <Line label={t("Tiền ra", "Money out")} value={formatMoney(report.totalExpense, currency)} tone="text-expense" />
      <Line label={t("Chênh lệch", "Net")} value={formatSigned(report.netAmount, currency, report.netAmount > 0)} />
      {!!report.otherChange && <Line label={t("Thay đổi khác", "Other changes")} value={formatSigned(report.otherChange, currency, report.otherChange > 0)} tone="text-muted" />}
      {report.closingBalance != null && (
        <div className="border-t pt-3">
          <Line label={t("Số dư cuối kỳ", "Closing balance")} value={formatMoney(report.closingBalance, currency)} />
        </div>
      )}
      <Line label={t("Chi trung bình mỗi ngày", "Average daily spending")} value={formatAverage(report.averageDailyExpense, currency)} />
      <p className="text-xs text-muted">
        {[
          t("Chưa gồm khoản ghi trước cho ngày sau.", "Transactions dated in the future aren't included."),
          report.otherChange && t("Thay đổi khác là chuyển ví, điều chỉnh số dư, khoản không tính vào báo cáo và ví không tính vào tổng.", "Other changes are transfers, balance adjustments, items left out of reports and wallets left out of the total."),
          report.hasOtherCurrency && t(`Chỉ tính ví ${currency}; chọn từng ví để xem loại tiền khác.`, en`Only ${currency} wallets are counted. Choose a single wallet to see other currencies.`),
        ].filter(Boolean).join(" ")}
      </p>
    </dl>
  )
}

function Charts({ period, unit, scope, only }: { period: ReportPeriod; unit: PeriodUnit; scope: ReportScope; only?: "income" | "expense" }) {
  const parts = useCashFlow(period.parts, scope)
  const trend = useCashFlow(period.trend, scope)
  const dayMonth = tinyDay
  const monthOnly = (day: string) => (language === "vi" ? `T${Number(day.slice(5, 7))}` : monthName(Number(day.slice(5, 7))))

  return (
    <>
      <Section title={PART_TITLE[period.partUnit]}>
        <Card>
          <QueryView query={parts}>
            {(flow) => (
              <FlowChart
                flow={flow}
                only={only}
                shortLabel={{ day: dayMonth, week: dayMonth, month: monthOnly, year: (day: string) => day.slice(0, 4) }[period.partUnit]}
                averageLabel={AVERAGE_LABEL[period.partUnit]}
              />
            )}
          </QueryView>
        </Card>
      </Section>
      {period.trend.length > 0 && (
        <Section title={{ month: t("6 tháng gần đây", "Last 6 months"), quarter: t("4 quý gần đây", "Last 4 quarters"), year: t("5 năm gần đây", "Last 5 years"), custom: "" }[unit]}>
          <Card>
            <QueryView query={trend}>
              {(flow) => (
                <FlowChart
                  flow={flow}
                  only={only}
                  shortLabel={(day) => (unit === "year" ? day.slice(0, 4) : unit === "quarter" ? `Q${(Number(day.slice(5, 7)) - 1) / 3 + 1}` : monthOnly(day))}
                  averageLabel={AVERAGE_LABEL[unit]}
                />
              )}
            </QueryView>
          </Card>
        </Section>
      )}
    </>
  )
}

export function ReportsPage() {
  const { params, month, set } = useUrlFilters()
  const search = useSearchParams()
  const [side, setSide] = useState("expense")
  const { data: wallets } = useWallets()
  const { data: categories } = useCategories()

  const from = params.get("from") ?? ""
  const to = params.get("to") ?? ""
  const by = params.get("by")
  const unit: PeriodUnit = by === "custom" && DAY.test(from) && DAY.test(to) && from <= to ? "custom" : by === "quarter" || by === "year" ? by : "month"
  const period = unit === "custom" ? customPeriod(from, to) : reportPeriod(unit, month)

  const scope = { walletId: params.get("walletId"), categoryId: params.get("categoryId") }
  const report = useReport(period.from, period.to, scope)
  const category = categories?.find((c) => c.id === scope.categoryId)
  const only = category && (isIncoming(category.transactionType) ? "income" : "expense")

  const linkWith = (changes: Record<string, string>) => {
    const next = new URLSearchParams(search)
    for (const [key, value] of Object.entries(changes)) {
      if (value) next.set(key, value)
      else next.delete(key)
    }
    return `/reports?${next}`
  }

  return (
    <>
      {scope.categoryId && (
        <Link href={linkWith({ categoryId: "" })} className="mb-3 inline-flex items-center gap-1.5 text-sm text-muted hover:text-foreground">
          <ArrowLeft className="size-4" /> {t("Mọi danh mục", "All categories")}
        </Link>
      )}
      <PageHeader title={scope.categoryId ? (category ? systemName(category.name) : t("Danh mục", "Category")) : t("Báo cáo", "Reports")}>
        <Select
          aria-label={t("Lọc theo ví", "Filter by wallet")}
          className="w-auto max-w-56"
          value={scope.walletId ?? ""}
          // Danh mục riêng của ví người khác không có ở ví mình, giữ lại là ra trang trống.
          onChange={(event) => set({ walletId: event.target.value || null, categoryId: null })}
        >
          <option value="">{t("Tất cả ví của tôi", "All my wallets")}</option>
          {wallets?.map((wallet) => (
            <option key={wallet.id} value={wallet.id}>
              {wallet.name}
            </option>
          ))}
        </Select>
        <PeriodPicker unit={unit} month={month} period={period} onChange={set} />
      </PageHeader>
      <QueryView query={report} rows={8}>
        {(data) => (
          <div className="grid items-start gap-6 xl:grid-cols-[minmax(0,1fr)_24rem]">
            <div className="flex min-w-0 flex-col gap-6">
              {only ? (
                <CategorySummary report={data} only={only} period={period} scope={scope} />
              ) : (
                <Card>
                  <div className="mb-4">
                    <Segmented label={t("Khoản chi hay khoản thu", "Expense or income")} options={SIDES} value={side} onSelect={setSide} />
                  </div>
                  <Breakdown
                    items={side === "income" ? data.income : data.expense}
                    currency={data.currency}
                    empty={side === "income" ? t("Chưa có khoản thu nào trong kỳ này.", "No income in this period.") : t("Chưa có khoản chi nào trong kỳ này.", "No spending in this period.")}
                    hrefOf={(categoryId) => linkWith({ categoryId })}
                  />
                </Card>
              )}
              <Charts period={period} unit={unit} scope={scope} only={only} />
            </div>
            <div className="order-first flex min-w-0 flex-col gap-6 xl:order-none">
              {!only && (
                <Card>
                  <CardTitle>{period.label}</CardTitle>
                  <Summary report={data} />
                </Card>
              )}
              {data.members.length > 0 && (
                <Card>
                  <CardTitle>{t("Theo người ghi", "By person")}</CardTitle>
                  <ul className="flex flex-col gap-3 text-sm">
                    {data.members.map((member, index) => (
                      <li key={index} className="flex flex-wrap justify-between gap-x-3">
                        <span className="font-medium">{member.name ?? t("Bạn", "You")}</span>
                        <span className="text-end">
                          {only !== "income" && <span className="block text-expense">{t("Chi", "Expense")} {formatMoney(member.expense, data.currency)}</span>}
                          {only !== "expense" && <span className="block text-income">{t("Thu", "Income")} {formatMoney(member.income, data.currency)}</span>}
                        </span>
                      </li>
                    ))}
                  </ul>
                </Card>
              )}
            </div>
          </div>
        )}
      </QueryView>
    </>
  )
}

function CategorySummary({ report, only, period, scope }: { report: Report; only: "income" | "expense"; period: ReportPeriod; scope: ReportScope }) {
  const line = report[only][0]
  const total = only === "income" ? report.totalIncome : report.totalExpense
  const average = only === "income" ? report.averageDailyIncome : report.averageDailyExpense
  const list = new URLSearchParams({ categoryId: scope.categoryId!, from: period.from, to: period.to, ...(scope.walletId && { walletId: scope.walletId }) })

  return (
    <Card>
      <CardTitle
        action={
          <Link href={`/transactions/search?${list}`} className="rounded-lg bg-primary/10 px-3 py-1.5 text-sm font-medium text-primary hover:bg-primary/20">
            {t("Xem giao dịch", "See transactions")}
          </Link>
        }
      >
        {period.label}
      </CardTitle>
      <dl className="flex flex-col gap-3">
        <Line label={only === "income" ? t("Tổng thu", "Total income") : t("Tổng chi", "Total spending")} value={formatMoney(total, report.currency)} />
        <Line label={t("Trung bình mỗi ngày", "Daily average")} value={formatAverage(average, report.currency)} />
        {line?.children.map((child) => (
          <Line
            key={child.categoryId}
            label={`${systemName(child.name)}${child.categoryId === line.categoryId ? ` ${t("(ghi thẳng)", "(directly)")}` : ""}, ${Math.round(child.percent)}%`}
            value={formatMoney(child.amount, report.currency)}
          />
        ))}
      </dl>
    </Card>
  )
}
