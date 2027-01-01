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
  { value: "", label: "Tất cả" },
  { value: "expense", label: "Khoản chi" },
  { value: "income", label: "Khoản thu" },
  { value: "debt", label: "Vay/Nợ" },
  { value: "transfer", label: "Chuyển ví" },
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
      ? "Số tiền từ phải nhỏ hơn hoặc bằng số tiền đến."
      : draft.from && draft.to && draft.from > draft.to
        ? "Ngày kết thúc phải từ ngày bắt đầu trở đi."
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
        <Field label="Từ khoá">
          {(props) => (
            <Input
              {...props}
              autoFocus
              maxLength={100}
              placeholder="Tên, ghi chú, danh mục, ví, người vay"
              value={draft.keyword}
              onChange={(event) => set({ keyword: event.target.value })}
            />
          )}
        </Field>
      </div>
      <Field label="Loại">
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
      <Field label="Ví">
        {(props) => (
          <Select {...props} value={draft.walletId} onChange={(event) => set({ walletId: event.target.value, categoryId: "" })}>
            <option value="">Tất cả ví của tôi</option>
            {wallets?.map((item) => (
              <option key={item.id} value={item.id}>
                {item.name}
              </option>
            ))}
          </Select>
        )}
      </Field>
      <Field label="Danh mục">
        {(props) => (
          <Select {...props} value={draft.categoryId} onChange={(event) => set({ categoryId: event.target.value })}>
            <option value="">Tất cả danh mục</option>
            {options.map((option) => (
              <option key={option.id} value={option.id}>
                {option.label}
              </option>
            ))}
          </Select>
        )}
      </Field>
      <div className="grid grid-cols-2 gap-2">
        <Field label="Số tiền từ">
          {(props) => <AmountInput {...props} currency={currency} value={draft.minAmount} onChange={(minAmount) => set({ minAmount })} />}
        </Field>
        <Field label="đến">
          {(props) => (
            <AmountInput {...props} currency={currency} value={draft.maxAmount} onChange={(maxAmount) => set({ maxAmount })} />
          )}
        </Field>
      </div>
      <Field label="Từ ngày">
        {(props) => <Input type="date" {...props} value={draft.from} onChange={(event) => set({ from: event.target.value })} />}
      </Field>
      <Field label="Đến ngày">
        {(props) => <Input type="date" {...props} value={draft.to} onChange={(event) => set({ to: event.target.value })} />}
      </Field>
      <div className="flex flex-wrap items-center justify-end gap-2 sm:col-span-2 lg:col-span-4">
        {error && (
          <p role="alert" className="mr-auto text-sm text-expense">
            {error}
          </p>
        )}
        <Button variant="ghost" onClick={() => onSearch({ ...draft, ...Object.fromEntries(FIELDS.map((name) => [name, ""])) })}>
          Xoá điều kiện
        </Button>
        <Button type="submit" disabled={!!error}>
          <Search /> Tìm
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
            <h2 className="font-bold">{transactionCount} giao dịch</h2>
            <CurrencyTotals totals={totals} incomeLabel="Tiền vào" expenseLabel="Tiền ra" />
            {hasUncounted && (
              <p className="text-xs text-muted">
                Tiền vào và tiền ra không gồm chuyển ví, điều chỉnh số dư và khoản không tính vào báo cáo.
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
      <PageHeader title="Tìm giao dịch" />
      <Card className="mb-6">
        {/* Bấm Back thì ô nhập phải theo địa chỉ, nên dựng lại form khi điều kiện đổi. */}
        <SearchForm key={JSON.stringify(draft)} initial={draft} onSearch={(next) => set({ ...next, page: null })} />
      </Card>
      {active ? (
        <div className="grid items-start gap-6 lg:grid-cols-[minmax(0,1fr)_20rem]">
          <div className="min-w-0">
            <SearchResults filter={filter} empty="Không có giao dịch nào khớp. Thử bỏ bớt điều kiện." />
          </div>
          <Summary filter={filter} />
        </div>
      ) : (
        <Card>
          <Empty>Nhập ít nhất một điều kiện để tìm trong toàn bộ lịch sử. Gõ không dấu vẫn tìm ra chữ có dấu.</Empty>
        </Card>
      )}
    </>
  )
}
