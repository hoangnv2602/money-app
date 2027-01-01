"use client"

import { Download } from "lucide-react"
import { useState } from "react"
import { useWallets } from "@/modules/wallets"
import { PageHeader } from "@/shared/components/PageHeader"
import { Card, QueryView } from "@/shared/components/states"
import { en, LOCALE, plural, t } from "@/shared/lib/i18n"
import { useMonthStart } from "@/shared/lib/monthStart"
import { Button } from "@/shared/ui/button"
import { Field, Input, Select } from "@/shared/ui/field"
import { Segmented } from "@/shared/ui/segmented"
import { currentMonth, dayKey, monthRange, shiftMonth } from "@/shared/utils/month"
import { BackToSettings } from "./BackToSettings"
import { writeCsv } from "./csv"
import { exportRows, matchesType, type ExportType } from "./exportRows"
import { useAllTransactions } from "./files.api"
import { writeXlsx } from "./xlsx"

const RANGES = [
  { value: "all", label: t("Toàn bộ", "All time") },
  { value: "thisMonth", label: t("Tháng này", "This month") },
  { value: "lastMonth", label: t("Tháng trước", "Last month") },
  { value: "thisYear", label: t("Năm nay", "This year") },
  { value: "custom", label: t("Tuỳ chọn", "Custom") },
]
const TYPES: { value: ExportType; label: string }[] = [
  { value: "all", label: t("Tất cả", "All") },
  { value: "expense", label: t("Khoản chi", "Expense") },
  { value: "income", label: t("Khoản thu", "Income") },
  { value: "debt", label: t("Vay/Nợ", "Debt") },
]
const FORMATS = [
  { value: "xlsx", label: "Excel (.xlsx)" },
  { value: "csv", label: "CSV (.csv)" },
]

function save(blob: Blob, name: string) {
  const url = URL.createObjectURL(blob)
  const link = document.createElement("a")
  link.href = url
  link.download = name
  link.click()
  // Thu hồi ngay thì vài trình duyệt chưa kịp đọc nội dung.
  setTimeout(() => URL.revokeObjectURL(url), 10_000)
}

const stamp = (now: Date) => `${dayKey(now).replaceAll("-", "")}-${now.toTimeString().slice(0, 8).replaceAll(":", "")}`

export function ExportPage() {
  const query = useAllTransactions()
  const { data: wallets = [] } = useWallets()
  const month = currentMonth(useMonthStart())
  const today = dayKey(new Date())

  const [walletId, setWalletId] = useState("")
  const [range, setRange] = useState("all")
  const [from, setFrom] = useState(dayKey(new Date(monthRange(month).startDate)))
  const [to, setTo] = useState(today)
  const [type, setType] = useState<ExportType>("all")
  const [format, setFormat] = useState("xlsx")
  const [failed, setFailed] = useState(false)

  const days = (key: typeof month): [string, string] => {
    const { startDate, endDate } = monthRange(key)
    return [dayKey(new Date(startDate)), dayKey(new Date(endDate))]
  }
  const [first, last] =
    range === "thisMonth"
      ? days(month)
      : range === "lastMonth"
        ? days(shiftMonth(month, -1))
        : range === "thisYear"
          ? [`${today.slice(0, 4)}-01-01`, `${today.slice(0, 4)}-12-31`]
          : range === "custom"
            ? [from, to]
            : ["", ""]

  return (
    <>
      <BackToSettings />
      <PageHeader title={t("Xuất giao dịch", "Export transactions")} />
      <QueryView query={query}>
        {(all) => {
          const selected = all.filter((tx) => {
            const day = dayKey(new Date(tx.transactionDate))
            return (!walletId || tx.walletId === walletId) && (!first || day >= first) && (!last || day <= last) && matchesType(tx, type)
          })
          const own = wallets.filter((wallet) => wallet.sharePermission == null)

          const run = async () => {
            setFailed(false)
            try {
              const rows = exportRows(selected, (id) => own.find((wallet) => wallet.id === id)?.currency ?? "")
              const content = format === "csv" ? writeCsv(rows) : await writeXlsx(rows, t("Giao dịch", "Transactions"))
              const mime = format === "csv" ? "text/csv;charset=utf-8" : "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"
              save(new Blob([content], { type: mime }), `${t("giao-dich", "transactions")}-${stamp(new Date())}.${format}`)
            } catch {
              setFailed(true)
            }
          }

          return (
            <Card className="flex max-w-2xl flex-col gap-5">
              <Field label={t("Ví", "Wallet")}>
                {(props) => (
                  <Select {...props} value={walletId} onChange={(event) => setWalletId(event.target.value)}>
                    <option value="">{t("Tất cả ví của tôi", "All my wallets")}</option>
                    {own.map((wallet) => (
                      <option key={wallet.id} value={wallet.id}>
                        {wallet.name}
                      </option>
                    ))}
                  </Select>
                )}
              </Field>
              <Field label={t("Khoảng thời gian", "Date range")}>
                {(props) => (
                  <Select {...props} value={range} onChange={(event) => setRange(event.target.value)}>
                    {RANGES.map((item) => (
                      <option key={item.value} value={item.value}>
                        {item.label}
                      </option>
                    ))}
                  </Select>
                )}
              </Field>
              {range === "custom" && (
                <div className="grid gap-4 sm:grid-cols-2">
                  <Field label={t("Từ ngày", "From")}>{(props) => <Input type="date" {...props} value={from} onChange={(event) => setFrom(event.target.value)} />}</Field>
                  <Field label={t("Đến ngày", "To")}>{(props) => <Input type="date" {...props} value={to} onChange={(event) => setTo(event.target.value)} />}</Field>
                </div>
              )}
              <div className="flex flex-col gap-2">
                <Segmented
                  label={t("Loại giao dịch", "Transaction type")}
                  options={TYPES}
                  value={type}
                  onSelect={(value) => setType(value as ExportType)}
                />
                {type !== "all" && <p className="text-xs text-muted">{t("Chuyển ví và điều chỉnh số dư chỉ có khi chọn “Tất cả”.", "Transfers and balance adjustments are only included with “All”.")}</p>}
              </div>
              <Segmented label={t("Định dạng", "Format")} options={FORMATS} value={format} onSelect={setFormat} />

              <div className="flex flex-wrap items-center justify-between gap-3 border-t pt-4">
                <p aria-live="polite" className="text-sm text-muted">
                  {selected.length > 0
                    ? t(`Sẽ xuất ${selected.length.toLocaleString(LOCALE)} giao dịch.`, en`${plural(selected.length, "transaction")} will be exported.`)
                    : t("Không có giao dịch nào khớp với lựa chọn này.", "No transactions match these choices.")}
                </p>
                <Button className="h-11" disabled={selected.length === 0} onClick={() => void run()}>
                  <Download /> {t("Xuất file", "Export file")}
                </Button>
              </div>
              {failed && (
                <p role="alert" className="text-sm text-expense">
                  {t("Chưa xuất được file. Hãy thử lại hoặc chọn định dạng CSV.", "Couldn't export the file. Please try again or choose CSV.")}
                </p>
              )}
            </Card>
          )
        }}
      </QueryView>
    </>
  )
}
