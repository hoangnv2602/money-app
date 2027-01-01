"use client"

import { Download } from "lucide-react"
import { useState } from "react"
import { useWallets } from "@/modules/wallets"
import { PageHeader } from "@/shared/components/PageHeader"
import { Card, QueryView } from "@/shared/components/states"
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
  { value: "all", label: "Toàn bộ" },
  { value: "thisMonth", label: "Tháng này" },
  { value: "lastMonth", label: "Tháng trước" },
  { value: "thisYear", label: "Năm nay" },
  { value: "custom", label: "Tuỳ chọn" },
]
const TYPES: { value: ExportType; label: string }[] = [
  { value: "all", label: "Tất cả" },
  { value: "expense", label: "Khoản chi" },
  { value: "income", label: "Khoản thu" },
  { value: "debt", label: "Vay/Nợ" },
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
      <PageHeader title="Xuất giao dịch" />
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
              const content = format === "csv" ? writeCsv(rows) : await writeXlsx(rows, "Giao dịch")
              const mime = format === "csv" ? "text/csv;charset=utf-8" : "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"
              save(new Blob([content], { type: mime }), `giao-dich-${stamp(new Date())}.${format}`)
            } catch {
              setFailed(true)
            }
          }

          return (
            <Card className="flex max-w-2xl flex-col gap-5">
              <Field label="Ví">
                {(props) => (
                  <Select {...props} value={walletId} onChange={(event) => setWalletId(event.target.value)}>
                    <option value="">Tất cả ví của tôi</option>
                    {own.map((wallet) => (
                      <option key={wallet.id} value={wallet.id}>
                        {wallet.name}
                      </option>
                    ))}
                  </Select>
                )}
              </Field>
              <Field label="Khoảng thời gian">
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
                  <Field label="Từ ngày">{(props) => <Input type="date" {...props} value={from} onChange={(event) => setFrom(event.target.value)} />}</Field>
                  <Field label="Đến ngày">{(props) => <Input type="date" {...props} value={to} onChange={(event) => setTo(event.target.value)} />}</Field>
                </div>
              )}
              <div className="flex flex-col gap-2">
                <Segmented
                  label="Loại giao dịch"
                  options={TYPES}
                  value={type}
                  onSelect={(value) => setType(value as ExportType)}
                />
                {type !== "all" && <p className="text-xs text-muted">Chuyển ví và điều chỉnh số dư chỉ có khi chọn “Tất cả”.</p>}
              </div>
              <Segmented label="Định dạng" options={FORMATS} value={format} onSelect={setFormat} />

              <div className="flex flex-wrap items-center justify-between gap-3 border-t pt-4">
                <p aria-live="polite" className="text-sm text-muted">
                  {selected.length > 0
                    ? `Sẽ xuất ${selected.length.toLocaleString("vi-VN")} giao dịch.`
                    : "Không có giao dịch nào khớp với lựa chọn này."}
                </p>
                <Button className="h-11" disabled={selected.length === 0} onClick={() => void run()}>
                  <Download /> Xuất file
                </Button>
              </div>
              {failed && (
                <p role="alert" className="text-sm text-expense">
                  Chưa xuất được file. Hãy thử lại hoặc chọn định dạng CSV.
                </p>
              )}
            </Card>
          )
        }}
      </QueryView>
    </>
  )
}
