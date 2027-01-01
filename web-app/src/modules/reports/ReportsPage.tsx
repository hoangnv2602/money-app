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
import { isIncoming } from "@/shared/lib/transactionType"
import { Select } from "@/shared/ui/field"
import { Segmented } from "@/shared/ui/segmented"
import { formatAverage, formatMoney, formatSigned } from "@/shared/utils/money"
import { Breakdown } from "./Breakdown"
import { FlowChart } from "./FlowChart"
import { PeriodPicker } from "./PeriodPicker"
import { customPeriod, reportPeriod, type PeriodUnit, type ReportPeriod } from "./reportPeriod"
import { useCashFlow, useReport, type Report, type ReportScope } from "./reports.api"

const DAY = /^\d{4}-\d{2}-\d{2}$/
const SIDES = [
  { value: "expense", label: "Khoản chi" },
  { value: "income", label: "Khoản thu" },
]
const PART_LABEL = { day: "ngày", week: "tuần", month: "tháng", year: "năm" }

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
      {report.openingBalance != null && <Line label="Số dư đầu kỳ" value={formatMoney(report.openingBalance, currency)} />}
      <Line label="Tiền vào" value={formatMoney(report.totalIncome, currency)} tone="text-income" />
      <Line label="Tiền ra" value={formatMoney(report.totalExpense, currency)} tone="text-expense" />
      <Line label="Chênh lệch" value={formatSigned(report.netAmount, currency, report.netAmount > 0)} />
      {!!report.otherChange && <Line label="Thay đổi khác" value={formatSigned(report.otherChange, currency, report.otherChange > 0)} tone="text-muted" />}
      {report.closingBalance != null && (
        <div className="border-t pt-3">
          <Line label="Số dư cuối kỳ" value={formatMoney(report.closingBalance, currency)} />
        </div>
      )}
      <Line label="Chi trung bình mỗi ngày" value={formatAverage(report.averageDailyExpense, currency)} />
      <p className="text-xs text-muted">
        Chưa gồm khoản ghi trước cho ngày sau.
        {!!report.otherChange && " Thay đổi khác là chuyển ví, điều chỉnh số dư, khoản không tính vào báo cáo và ví không tính vào tổng."}
        {report.hasOtherCurrency && ` Chỉ tính ví ${currency}; chọn từng ví để xem loại tiền khác.`}
      </p>
    </dl>
  )
}

function Charts({ period, unit, scope, only }: { period: ReportPeriod; unit: PeriodUnit; scope: ReportScope; only?: "income" | "expense" }) {
  const parts = useCashFlow(period.parts, scope)
  const trend = useCashFlow(period.trend, scope)
  const dayMonth = (day: string) => `${Number(day.slice(8))}/${Number(day.slice(5, 7))}`
  const monthOnly = (day: string) => `T${Number(day.slice(5, 7))}`

  return (
    <>
      <Section title={`Theo ${PART_LABEL[period.partUnit]}`}>
        <Card>
          <QueryView query={parts}>
            {(flow) => (
              <FlowChart
                flow={flow}
                only={only}
                shortLabel={{ day: dayMonth, week: dayMonth, month: monthOnly, year: (day: string) => day.slice(0, 4) }[period.partUnit]}
                averageLabel={`Trung bình mỗi ${PART_LABEL[period.partUnit]}`}
              />
            )}
          </QueryView>
        </Card>
      </Section>
      {period.trend.length > 0 && (
        <Section title={{ month: "6 tháng gần đây", quarter: "4 quý gần đây", year: "5 năm gần đây", custom: "" }[unit]}>
          <Card>
            <QueryView query={trend}>
              {(flow) => (
                <FlowChart
                  flow={flow}
                  only={only}
                  shortLabel={(day) => (unit === "year" ? day.slice(0, 4) : unit === "quarter" ? `Q${(Number(day.slice(5, 7)) - 1) / 3 + 1}` : monthOnly(day))}
                  averageLabel={`Trung bình mỗi ${{ month: "tháng", quarter: "quý", year: "năm", custom: "kỳ" }[unit]}`}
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
          <ArrowLeft className="size-4" /> Mọi danh mục
        </Link>
      )}
      <PageHeader title={scope.categoryId ? (category?.name ?? "Danh mục") : "Báo cáo"}>
        <Select
          aria-label="Lọc theo ví"
          className="w-auto max-w-56"
          value={scope.walletId ?? ""}
          // Danh mục riêng của ví người khác không có ở ví mình, giữ lại là ra trang trống.
          onChange={(event) => set({ walletId: event.target.value || null, categoryId: null })}
        >
          <option value="">Tất cả ví của tôi</option>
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
                    <Segmented label="Khoản chi hay khoản thu" options={SIDES} value={side} onSelect={setSide} />
                  </div>
                  <Breakdown
                    items={side === "income" ? data.income : data.expense}
                    currency={data.currency}
                    empty={side === "income" ? "Chưa có khoản thu nào trong kỳ này." : "Chưa có khoản chi nào trong kỳ này."}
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
                  <CardTitle>Theo người ghi</CardTitle>
                  <ul className="flex flex-col gap-3 text-sm">
                    {data.members.map((member, index) => (
                      <li key={index} className="flex flex-wrap justify-between gap-x-3">
                        <span className="font-medium">{member.name ?? "Bạn"}</span>
                        <span className="text-right">
                          {only !== "income" && <span className="block text-expense">Chi {formatMoney(member.expense, data.currency)}</span>}
                          {only !== "expense" && <span className="block text-income">Thu {formatMoney(member.income, data.currency)}</span>}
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
          <Link href={`/transactions/search?${list}`} className="text-sm font-medium text-primary hover:underline">
            Xem giao dịch
          </Link>
        }
      >
        {period.label}
      </CardTitle>
      <dl className="flex flex-col gap-3">
        <Line label={only === "income" ? "Tổng thu" : "Tổng chi"} value={formatMoney(total, report.currency)} />
        <Line label="Trung bình mỗi ngày" value={formatAverage(average, report.currency)} />
        {line?.children.map((child) => (
          <Line
            key={child.categoryId}
            label={`${child.name}${child.categoryId === line.categoryId ? " (ghi thẳng)" : ""}, ${Math.round(child.percent)}%`}
            value={formatMoney(child.amount, report.currency)}
          />
        ))}
      </dl>
    </Card>
  )
}
