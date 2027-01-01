"use client"

import { CircleCheck, Pencil, Plus, RotateCcw, SkipForward, Trash2 } from "lucide-react"
import { useState } from "react"
import { toast } from "sonner"
import { useTransactionDialog, type TransactionDraft } from "@/modules/transactions"
import { ConfirmDialog } from "@/shared/components/ConfirmDialog"
import { PageHeader } from "@/shared/components/PageHeader"
import { Card, Empty, QueryView } from "@/shared/components/states"
import { errorMessage } from "@/shared/lib/http"
import { Button } from "@/shared/ui/button"
import { OptionMenu, type MenuOption } from "@/shared/ui/menu"
import { formatMoney } from "@/shared/utils/money"
import { dayKey, formatDay } from "@/shared/utils/month"
import { RuleDialog } from "./RuleDialog"
import { dueWhen, frequencyLabel, useBills, useDeleteRule, useUpdateRule, type BillGroup, type RecurringRule } from "./recurring.api"

const TITLES: Record<BillGroup["key"], string> = {
  overdue: "Quá hạn",
  soon: "Đến hạn trong 7 ngày",
  later: "Sắp tới",
  finished: "Đã kết thúc",
}

const localDay = (date: string) => formatDay(dayKey(new Date(date)))

/** Mở form thêm giao dịch điền sẵn, để sửa được số tiền của kỳ này trước khi ghi. */
const payment = (bill: RecurringRule): TransactionDraft => ({
  title: "Trả hoá đơn",
  done: "Đã trả hoá đơn.",
  walletId: bill.walletId,
  categoryId: bill.categoryId,
  amount: bill.amount,
  note: bill.description,
  billId: bill.id,
  billDueDate: bill.nextRunDate,
})

type Ask = { bill: RecurringRule; kind: "skip" | "delete" }

function BillRow({ bill, options }: { bill: RecurringRule; options: MenuOption[] }) {
  const { openNew } = useTransactionDialog()
  return (
    <li className="flex items-center gap-2 rounded-2xl bg-card py-3 pr-2 pl-4 shadow-card">
      <div className="min-w-0 flex-1">
        <p className="font-medium wrap-anywhere">{bill.description}</p>
        <p className="font-bold">{formatMoney(bill.amount, bill.walletCurrency ?? "")}</p>
        {bill.isActive && (
          <p className={`text-xs ${bill.daysUntilNextRun < 0 ? "text-expense" : "text-muted"}`}>
            Hạn {localDay(bill.nextRunDate)}, {dueWhen(bill.daysUntilNextRun)}
          </p>
        )}
        <p className="text-xs text-muted">{[frequencyLabel(bill.frequency), bill.categoryName, bill.walletName].filter(Boolean).join(" • ")}</p>
        {bill.lastRunDate && <p className="text-xs text-muted">Kỳ gần nhất đã xong: {localDay(bill.lastRunDate)}</p>}
      </div>
      {bill.isActive && <Button onClick={() => openNew(payment(bill))}>Trả</Button>}
      <OptionMenu label={`Tuỳ chọn cho ${bill.description}`} options={options} />
    </li>
  )
}

function AskDialog({ ask: { bill, kind }, onClose }: { ask: Ask; onClose: () => void }) {
  const update = useUpdateRule()
  const remove = useDeleteRule()
  const done = (text: string) => () => {
    toast.success(text)
    onClose()
  }

  return kind === "skip" ? (
    <ConfirmDialog
      title={`Bỏ qua kỳ ${localDay(bill.nextRunDate)}?`}
      message="Hoá đơn chuyển sang kỳ sau và không ghi khoản chi nào."
      action="Bỏ qua"
      pending={update.isPending}
      error={update.error}
      onConfirm={() => update.mutate({ id: bill.id, input: { skipDueDate: bill.nextRunDate } }, { onSuccess: done("Đã chuyển sang kỳ sau.") })}
      onClose={onClose}
    />
  ) : (
    <ConfirmDialog
      title="Xoá hoá đơn?"
      message={`Xoá “${bill.description}”? Các khoản đã trả vẫn còn trong sổ.`}
      action="Xoá"
      danger
      pending={remove.isPending}
      error={remove.error}
      onConfirm={() => remove.mutate(bill.id, { onSuccess: done("Đã xoá hoá đơn.") })}
      onClose={onClose}
    />
  )
}

export function BillsPage() {
  const query = useBills()
  const update = useUpdateRule()
  const [editing, setEditing] = useState<{ bill?: RecurringRule } | null>(null)
  const [ask, setAsk] = useState<Ask | null>(null)

  const setActive = (bill: RecurringRule, isActive: boolean) =>
    update.mutate({ id: bill.id, input: { isActive } }, { onError: (error) => toast.error(errorMessage(error)) })

  const optionsOf = (bill: RecurringRule): MenuOption[] => [
    ...(bill.isActive ? [{ label: "Bỏ qua kỳ này", icon: <SkipForward />, onSelect: () => setAsk({ bill, kind: "skip" }) }] : []),
    { label: "Sửa hoá đơn", icon: <Pencil />, onSelect: () => setEditing({ bill }) },
    bill.isActive
      ? { label: "Kết thúc hoá đơn", icon: <CircleCheck />, onSelect: () => setActive(bill, false) }
      : { label: "Dùng lại hoá đơn", icon: <RotateCcw />, onSelect: () => setActive(bill, true) },
    { label: "Xoá", icon: <Trash2 />, danger: true, onSelect: () => setAsk({ bill, kind: "delete" }) },
  ]

  return (
    <>
      <PageHeader title="Hoá đơn">
        <Button className="h-11" onClick={() => setEditing({})}>
          <Plus /> Thêm hoá đơn
        </Button>
      </PageHeader>
      <QueryView query={query}>
        {(groups) =>
          groups.length === 0 ? (
            <Card>
              <Empty>
                Chưa có hoá đơn. Thêm tiền điện, nước, internet, học phí... để thấy khoản nào sắp tới hạn. Hoá đơn chỉ ghi vào sổ khi
                bạn bấm Trả.
              </Empty>
            </Card>
          ) : (
            <div className="flex flex-col gap-6">
              {groups.map((group) => (
                <section key={group.key} className="flex flex-col gap-2.5">
                  <div className="flex items-start justify-between gap-3">
                    <h2 className="font-bold">
                      {TITLES[group.key]} ({group.bills.length})
                    </h2>
                    <div className="text-right text-sm font-bold text-muted">
                      {group.totals.map((total) => (
                        <p key={total.currency}>{formatMoney(total.amount, total.currency)}</p>
                      ))}
                    </div>
                  </div>
                  <ul className="grid gap-3 lg:grid-cols-2">
                    {group.bills.map((bill) => (
                      <BillRow key={bill.id} bill={bill} options={optionsOf(bill)} />
                    ))}
                  </ul>
                </section>
              ))}
            </div>
          )
        }
      </QueryView>
      {editing && <RuleDialog isBill existing={editing.bill} onClose={() => setEditing(null)} />}
      {ask && <AskDialog ask={ask} onClose={() => setAsk(null)} />}
    </>
  )
}
