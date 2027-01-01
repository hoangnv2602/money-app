"use client"

import { FileSpreadsheet, TriangleAlert } from "lucide-react"
import { useState, type ReactNode } from "react"
import { useCategoryOptions, type Category } from "@/modules/categories"
import type { Wallet } from "@/modules/wallets"
import { Toggle } from "@/shared/components/FormDialog"
import { Card, CardTitle } from "@/shared/components/states"
import { en, formatCount, plural, t } from "@/shared/lib/i18n"
import { isIncoming } from "@/shared/lib/transactionType"
import { Button } from "@/shared/ui/button"
import { Select } from "@/shared/ui/field"
import { guessCurrency } from "@/shared/utils/currency"
import { formatMoney, formatSigned } from "@/shared/utils/money"
import { dayKey, formatDay } from "@/shared/utils/month"
import type { PersonMatch } from "./importPeople"
import type { ImportPlan } from "./importPlan"
import { FIELDS, type FieldKey, type ImportTable } from "./importTable"

const SAMPLE = 8
const SHORT_LIST = 5
const MAX_ISSUES = 100

const count = formatCount
const dateText = (date: Date) => formatDay(dayKey(date))

/** Một dòng "thứ trong file → thứ trong sổ". */
const Mapping = ({ label, hint, children }: { label: ReactNode; hint?: string; children: ReactNode }) => (
  <label className="grid grid-cols-[minmax(0,1fr)_minmax(0,1.2fr)] items-center gap-3 text-sm">
    <span className="min-w-0">
      <span className="block truncate">{label}</span>
      {hint && <span className="block text-xs text-muted">{hint}</span>}
    </span>
    {children}
  </label>
)

const sampleOf = (table: ImportTable, column: number) =>
  table.rows
    .slice(0, 50)
    .flatMap((row) => {
      const cell = row[column] ?? null
      const text = cell instanceof Date ? dateText(cell) : String(cell ?? "").trim()
      return text ? [text] : []
    })
    .slice(0, 2)
    .join(", ")
    .slice(0, 40)

export function ImportPreview({
  fileName,
  table,
  plan,
  wallets,
  categories,
  people,
  samePeople,
  personOf,
  keepBalance,
  pending,
  blocked,
  alerts,
  onOtherFile,
  onColumn,
  onWallet,
  onCategory,
  onSamePerson,
  onKeepBalance,
  onImport,
}: {
  fileName: string
  table: ImportTable
  /** Null khi chưa biết cột ngày và cột số tiền. */
  plan: ImportPlan | null
  wallets: Wallet[]
  categories: Category[]
  people: PersonMatch[]
  samePeople: string[]
  personOf: (name: string) => string
  keepBalance: boolean
  pending: boolean
  blocked: boolean
  alerts: ReactNode
  onOtherFile: () => void
  onColumn: (field: FieldKey, column: number | null) => void
  onWallet: (name: string, wallet: Wallet) => void
  /** Null = tạo danh mục mới. */
  onCategory: (key: string, category: Category | null) => void
  onSamePerson: (key: string, same: boolean) => void
  onKeepBalance: (keep: boolean) => void
  onImport: () => void
}) {
  const toOptions = useCategoryOptions()
  const [showAll, setShowAll] = useState(false)
  const total = plan?.transactions.length ?? 0
  const times = plan?.transactions.map((item) => item.row.date.getTime()) ?? []
  const [from, to] = times.reduce(([min, max], time) => [Math.min(min, time), Math.max(max, time)], [Infinity, -Infinity])
  const currencyOf = (id: string) => wallets.find((wallet) => wallet.id === id)?.currency ?? guessCurrency()

  return (
    <div className="grid items-start gap-6 xl:grid-cols-[minmax(0,1fr)_26rem]">
      <div className="flex min-w-0 flex-col gap-6">
        <Card className="flex flex-col gap-4">
          <div className="flex flex-wrap items-center gap-3">
            <FileSpreadsheet aria-hidden className="size-6 shrink-0 text-primary" />
            <div className="min-w-40 flex-1">
              <p className="truncate font-medium">{fileName}</p>
              <p className="text-sm text-muted">
                {!plan
                  ? t("Hãy cho biết cột nào là ngày và cột nào là số tiền.", "Tell us which column is the date and which is the amount.")
                  : total === 0
                    ? t("Không có giao dịch nào mới để nhập.", "There are no new transactions to import.")
                    : t(`${count(total)} giao dịch, từ ${dateText(new Date(from))} đến ${dateText(new Date(to))}`, en`${plural(total, "transaction")}, from ${dateText(new Date(from))} to ${dateText(new Date(to))}`)}
              </p>
            </div>
            <Button variant="outline" disabled={pending} onClick={onOtherFile}>
              {t("Chọn file khác", "Choose another file")}
            </Button>
          </div>
          {plan && plan.duplicates > 0 && <p className="text-sm text-muted">{t(`${count(plan.duplicates)} giao dịch đã có trong sổ nên bỏ qua.`, en`Skipped ${plural(plan.duplicates, "transaction")} already in your books.`)}</p>}
          {plan?.transactions.some((item) => item.row.kind === "transfer") && (
            <p className="text-sm text-muted">{t("Khoản chuyển ví được ghi thành điều chỉnh số dư, không tính là thu hay chi.", "Transfers are recorded as balance adjustments and don't count as income or expense.")}</p>
          )}
          {plan && plan.issues.length > 0 && (
            <details className="rounded-xl bg-warning/10 px-3.5 py-2.5 text-sm">
              <summary className="cursor-pointer font-medium">
                <TriangleAlert aria-hidden className="me-1.5 inline size-4 text-warning" />
                {t(`${count(plan.issues.length)} dòng không nhập được`, en`${plural(plan.issues.length, "row")} couldn't be imported`)}
              </summary>
              <ul className="mt-2 max-h-56 overflow-y-auto">
                {plan.issues.slice(0, MAX_ISSUES).map((issue) => (
                  <li key={issue.line}>{t(`Dòng ${issue.line}: ${issue.reason}`, en`Row ${issue.line}: ${issue.reason}`)}</li>
                ))}
                {plan.issues.length > MAX_ISSUES && <li>{t(`và ${count(plan.issues.length - MAX_ISSUES)} dòng nữa`, en`and ${count(plan.issues.length - MAX_ISSUES)} more rows`)}</li>}
              </ul>
            </details>
          )}
          {alerts}
          {total > 0 && (
            <Button className="h-11 self-start" disabled={pending || blocked} onClick={onImport}>
              {pending ? t("Đang nhập…", "Importing…") : t(`Nhập ${count(total)} giao dịch`, en`Import ${plural(total, "transaction")}`)}
            </Button>
          )}
        </Card>

        {plan && total > 0 && (
          <Card>
            <CardTitle>{t("Xem trước", "Preview")}</CardTitle>
            <ul className="flex flex-col divide-y">
              {plan.transactions.slice(0, SAMPLE).map((item) => {
                const group = plan.categoryGroups.find((g) => g.key === item.newCategoryKey)
                const incoming = isIncoming(item.type)
                return (
                  <li key={item.row.line} className="flex items-center gap-3 py-2.5 text-sm">
                    <span className="min-w-0 flex-1">
                      <span className="block truncate font-medium">{item.category?.name ?? group?.newName ?? t("Điều chỉnh số dư", "Balance adjustment")}</span>
                      <span className="block truncate text-xs text-muted">
                        {[dateText(item.row.date), personOf(item.row.person), item.row.note].filter(Boolean).join(" • ")}
                      </span>
                    </span>
                    <span className={`font-bold ${incoming ? "text-income" : "text-expense"}`}>
                      {formatSigned(item.row.amount, currencyOf(item.walletId), incoming)}
                    </span>
                  </li>
                )
              })}
            </ul>
            {total > SAMPLE && <p className="pt-2 text-xs text-muted">{t(`và ${count(total - SAMPLE)} giao dịch nữa`, en`and ${count(total - SAMPLE)} more transactions`)}</p>}
          </Card>
        )}
      </div>

      <fieldset disabled={pending} className="flex min-w-0 flex-col gap-6">
        <legend className="sr-only">{t("Cách nhập", "How to import")}</legend>
        {plan && plan.wallets.size > 0 && (
          <Card className="flex flex-col gap-3">
            <CardTitle>{t("Nhập vào ví", "Import into wallet")}</CardTitle>
            {[...plan.wallets].map(([name, wallet]) => (
              <Mapping key={name} label={name || t("Tất cả giao dịch", "All transactions")}>
                <Select
                  value={wallet.id}
                  onChange={(event) => {
                    const chosen = wallets.find((item) => item.id === event.target.value)
                    if (chosen) onWallet(name, chosen)
                  }}
                >
                  {wallets
                    .filter((item) => item.isActive || item.id === wallet.id)
                    .map((item) => (
                      <option key={item.id} value={item.id}>
                        {item.name} ({item.currency})
                      </option>
                    ))}
                </Select>
              </Mapping>
            ))}
          </Card>
        )}

        {people.length > 0 && (
          <Card className="flex flex-col gap-3">
            <CardTitle>{t("Tên gần giống nhau", "Similar names")}</CardTitle>
            <p className="text-sm text-muted">{t("Bật nếu đây là cùng một người, để sổ nợ không tách thành hai.", "Turn on if they are the same person, so the debt book doesn't split them in two.")}</p>
            {people.map(({ key, name, target }) => (
              <Toggle
                key={key}
                label={t(`Ghi ${name} thành ${target}`, en`Record ${name} as ${target}`)}
                checked={samePeople.includes(key)}
                onChange={(event) => onSamePerson(key, event.target.checked)}
              />
            ))}
          </Card>
        )}

        {plan && plan.balanceChanges.size > 0 && (
          <Card className="flex flex-col gap-3">
            <Toggle
              label={t("Giữ nguyên số dư ví", "Keep wallet balances")}
              hint={t("Bật khi số dư ví đang đúng với thực tế: một khoản điều chỉnh được thêm trước giao dịch đầu tiên để bù lại. Tắt khi ví mới, chưa có tiền.", "Turn on if your wallet balance is already correct: an adjustment is added before the first transaction to make up the difference. Turn off if the wallet is new and empty.")}
              checked={keepBalance}
              onChange={(event) => onKeepBalance(event.target.checked)}
            />
            <dl className="flex flex-col gap-2 border-t pt-3 text-sm">
              {wallets
                .filter((wallet) => plan.balanceChanges.has(wallet.id))
                .map((wallet) => (
                  <div key={wallet.id} className="flex flex-wrap justify-between gap-x-3">
                    <dt className="text-muted">{t(`Số dư sau khi nhập · ${wallet.name}`, en`Balance after import · ${wallet.name}`)}</dt>
                    <dd className="font-bold">
                      {formatMoney(wallet.balance + (keepBalance ? 0 : (plan.balanceChanges.get(wallet.id) ?? 0)), wallet.currency)}
                    </dd>
                  </div>
                ))}
            </dl>
          </Card>
        )}

        {plan && plan.categoryGroups.length > 0 && (
          <Card className="flex flex-col gap-3">
            <CardTitle>{t("Danh mục chưa có", "Categories you don't have")}</CardTitle>
            {plan.categoryGroups.slice(0, showAll ? undefined : SHORT_LIST).map((group) => (
              <Mapping
                key={group.key}
                label={group.name || t("Không ghi danh mục", "No category given")}
                hint={t(`${count(group.count)} khoản ${group.isOutgoing ? "chi" : "thu"}`, en`${plural(group.count, "transaction")}`)}
              >
                <Select
                  value={group.category?.id ?? ""}
                  onChange={(event) => onCategory(group.key, categories.find((item) => item.id === event.target.value) ?? null)}
                >
                  <option value="">{t(`Tạo mới “${group.newName}”`, en`Create “${group.newName}”`)}</option>
                  {toOptions(categories.filter((c) => c.isActive && isIncoming(c.transactionType) !== group.isOutgoing)).map((option) => (
                    <option key={option.id} value={option.id}>
                      {option.label}
                    </option>
                  ))}
                </Select>
              </Mapping>
            ))}
            {!showAll && plan.categoryGroups.length > SHORT_LIST && (
              <Button variant="outline" onClick={() => setShowAll(true)}>{t(`Xem tất cả (${plan.categoryGroups.length})`, en`See all (${plan.categoryGroups.length})`)}</Button>
            )}
          </Card>
        )}

        <Card className="flex flex-col gap-3">
          <CardTitle>{t("Cột trong file", "Columns in the file")}</CardTitle>
          {FIELDS.map((field) => (
            <Mapping key={field.key} label={field.label}>
              <Select
                value={table.columns[field.key] ?? ""}
                onChange={(event) => onColumn(field.key, event.target.value === "" ? null : Number(event.target.value))}
              >
                <option value="">{t("Không có", "None")}</option>
                {table.headers.map((header, index) => {
                  const sample = sampleOf(table, index)
                  return (
                    <option key={index} value={index}>
                      {header}
                      {sample && ` (${sample})`}
                    </option>
                  )
                })}
              </Select>
            </Mapping>
          ))}
        </Card>
      </fieldset>
    </div>
  )
}
