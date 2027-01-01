"use client"

import { Search } from "lucide-react"
import { useState } from "react"
import { useCategories, useCategoryOptions } from "@/modules/categories"
import { isShared, useWallets } from "@/modules/wallets"
import { AmountInput } from "@/shared/components/AmountInput"
import { CurrencyTotals } from "@/shared/components/CurrencyTotals"
import { useUrlFilters } from "@/shared/components/MonthNav"
import { PageHeader } from "@/shared/components/PageHeader"
import { Card, Empty, QueryView } from "@/shared/components/states"
import { en, plural, t } from "@/shared/lib/i18n"
import { Button } from "@/shared/ui/button"
import { Field, Input, Select } from "@/shared/ui/field"
import { guessCurrency } from "@/shared/utils/currency"
import { dayEnd, dayStart } from "@/shared/utils/month"
import { BackToLedger } from "./BackToLedger"
import { SearchResults } from "./SearchResults"
import { useSearchTotals, type SearchFilter } from "./search.api"

const FIELDS = ["keyword", "walletId", "categoryId", "type", "minAmount", "maxAmount", "from", "to"] as const
type Draft = Record<(typeof FIELDS)[number], string>

const TYPES = [
  { value: "", label: t("Tất cả", "All") },
  { value: "expense", label: t("Khoản chi", "Expense") },
  { value: "income", label: t("Khoản thu", "Income") },
  { value: "debt", label: t("Vay/Nợ", "Debt") },
  { value: "transfer", label: t("Chuyển ví", "Transfer") },
]

function SearchForm({ initial, onSearch }: { initial: Draft; onSearch: (draft: Draft) => void }) {
  const [draft, setDraft] = useState(initial)
  const { data: wallets } = useWallets()
  const { data: categories } = useCategories()
  const toOptions = useCategoryOptions()
  const set = (changes: Partial<Draft>) => setDraft((current) => ({ ...current, ...changes }))

  const wallet = wallets?.find((w) => w.id === draft.walletId)
  // Ví của ai thì dùng danh mục riêng của người đó.
  const ownerId = (wallet ?? wallets?.find((w) => !isShared(w)))?.customerId
  const options = toOptions(categories?.filter((c) => c.isSystem || c.customerId === ownerId) ?? [])
  const currency = wallet?.currency ?? guessCurrency()

  const error =
    draft.minAmount && draft.maxAmount && Number(draft.minAmount) > Number(draft.maxAmount)
      ? t("Số tiền từ phải nhỏ hơn hoặc bằng số tiền đến.", "The minimum amount can't be greater than the maximum amount.")
      : draft.from && draft.to && draft.from > draft.to
        ? t("Ngày kết thúc phải từ ngày bắt đầu trở đi.", "End date can't be before the start date.")
        : null

  return (
    <form
      className="grid gap-4 sm:grid-cols-2 lg:grid-cols-4"
      onSubmit={(event) => {
        event.preventDefault()
        if (!error) onSearch(draft)
      }}
    >
      <div className="sm:col-span-2">
        <Field label={t("Từ khoá", "Search text")}>
          {(props) => (
            <Input
              {...props}
              autoFocus
              maxLength={100}
              placeholder={t("Tên, ghi chú, danh mục, ví, người vay", "Name, note, category, wallet, borrower")}
              value={draft.keyword}
              onChange={(event) => set({ keyword: event.target.value })}
            />
          )}
        </Field>
      </div>
      <Field label={t("Loại", "Type")}>
        {(props) => (
          <Select {...props} value={draft.type} onChange={(event) => set({ type: event.target.value })}>
            {TYPES.map((type) => (
              <option key={type.value} value={type.value}>
                {type.label}
              </option>
            ))}
          </Select>
        )}
      </Field>
      <Field label={t("Ví", "Wallet")}>
        {(props) => (
          <Select {...props} value={draft.walletId} onChange={(event) => set({ walletId: event.target.value, categoryId: "" })}>
            <option value="">{t("Tất cả ví của tôi", "All my wallets")}</option>
            {wallets?.map((item) => (
              <option key={item.id} value={item.id}>
                {item.name}
              </option>
            ))}
          </Select>
        )}
      </Field>
      <Field label={t("Danh mục", "Category")}>
        {(props) => (
          <Select {...props} value={draft.categoryId} onChange={(event) => set({ categoryId: event.target.value })}>
            <option value="">{t("Tất cả danh mục", "All categories")}</option>
            {options.map((option) => (
              <option key={option.id} value={option.id}>
                {option.label}
              </option>
            ))}
          </Select>
        )}
      </Field>
      <div className="grid grid-cols-2 gap-2">
        <Field label={t("Số tiền từ", "Amount from")}>
          {(props) => <AmountInput {...props} currency={currency} value={draft.minAmount} onChange={(minAmount) => set({ minAmount })} />}
        </Field>
        <Field label={t("đến", "to")}>
          {(props) => (
            <AmountInput {...props} currency={currency} value={draft.maxAmount} onChange={(maxAmount) => set({ maxAmount })} />
          )}
        </Field>
      </div>
      <Field label={t("Từ ngày", "From")}>
        {(props) => <Input type="date" {...props} value={draft.from} onChange={(event) => set({ from: event.target.value })} />}
      </Field>
      <Field label={t("Đến ngày", "To")}>
        {(props) => <Input type="date" {...props} value={draft.to} onChange={(event) => set({ to: event.target.value })} />}
      </Field>
      <div className="flex flex-wrap items-center justify-end gap-2 sm:col-span-2 lg:col-span-4">
        {error && (
          <p role="alert" className="me-auto text-sm text-expense">
            {error}
          </p>
        )}
        <Button variant="ghost" onClick={() => onSearch({ ...draft, ...Object.fromEntries(FIELDS.map((name) => [name, ""])) })}>
          {t("Xoá điều kiện", "Clear filters")}
        </Button>
        <Button type="submit" disabled={!!error}>
          <Search /> {t("Tìm", "Search")}
        </Button>
      </div>
    </form>
  )
}

function Summary({ filter }: { filter: SearchFilter }) {
  const query = useSearchTotals(filter)
  return (
    <Card className="order-first flex flex-col gap-3 lg:sticky lg:top-8 lg:order-last">
      <QueryView query={query} rows={2}>
        {({ transactionCount, totals, hasUncounted }) => (
          <>
            <h2 className="font-bold">{t(`${transactionCount} giao dịch`, en`${plural(transactionCount, "transaction")}`)}</h2>
            <CurrencyTotals totals={totals} incomeLabel={t("Tiền vào", "Money in")} expenseLabel={t("Tiền ra", "Money out")} />
            {hasUncounted && (
              <p className="text-xs text-muted">
                {t("Tiền vào và tiền ra không gồm chuyển ví, điều chỉnh số dư và khoản không tính vào báo cáo.", "Money in and money out don't include transfers, balance adjustments or items left out of reports.")}
              </p>
            )}
          </>
        )}
      </QueryView>
    </Card>
  )
}

export function SearchPage() {
  const { params, set } = useUrlFilters()
  const draft = Object.fromEntries(FIELDS.map((name) => [name, params.get(name) ?? ""])) as Draft
  const active = FIELDS.some((name) => draft[name])
  const { from, to, ...rest } = draft
  const filter: SearchFilter = { ...rest, startDate: from ? dayStart(from) : undefined, endDate: to ? dayEnd(to) : undefined }

  return (
    <>
      <BackToLedger />
      <PageHeader title={t("Tìm giao dịch", "Search transactions")} />
      <Card className="mb-6">
        {/* Bấm Back thì ô nhập phải theo địa chỉ, nên dựng lại form khi điều kiện đổi. */}
        <SearchForm key={JSON.stringify(draft)} initial={draft} onSearch={(next) => set({ ...next, page: null })} />
      </Card>
      {active ? (
        <div className="grid items-start gap-6 lg:grid-cols-[minmax(0,1fr)_20rem]">
          <div className="min-w-0">
            <SearchResults filter={filter} empty={t("Không có giao dịch nào khớp. Thử bỏ bớt điều kiện.", "No transactions match. Try removing some filters.")} />
          </div>
          <Summary filter={filter} />
        </div>
      ) : (
        <Card>
          <Empty>{t("Nhập ít nhất một điều kiện để tìm trong toàn bộ lịch sử. Gõ không dấu vẫn tìm ra chữ có dấu.", "Enter at least one filter to search your whole history. Accents don't matter.")}</Empty>
        </Card>
      )}
    </>
  )
}
