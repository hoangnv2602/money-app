"use client"

import { Plus, Repeat } from "lucide-react"
import { useState } from "react"
import { PageHeader } from "@/shared/components/PageHeader"
import { Card, Empty, QueryView } from "@/shared/components/states"
import { en, t } from "@/shared/lib/i18n"
import { isIncoming } from "@/shared/lib/transactionType"
import { Button } from "@/shared/ui/button"
import { cn } from "@/shared/utils/cn"
import { formatSigned } from "@/shared/utils/money"
import { dayKey, formatDay } from "@/shared/utils/month"
import { systemName } from "@/shared/utils/systemNames"
import { RuleDialog } from "./RuleDialog"
import { frequencyLabel, useRecurring, type RecurringRule } from "./recurring.api"

function RuleCard({ rule, onEdit }: { rule: RecurringRule; onEdit: () => void }) {
  const incoming = isIncoming(rule.transactionType)
  return (
    <li>
      <button
        type="button"
        onClick={onEdit}
        className={cn("flex h-full w-full items-center gap-3 rounded-2xl bg-card p-4 text-start shadow-card transition hover:ring-2 hover:ring-primary/40", !rule.isActive && "opacity-60")}
      >
        <span aria-hidden className={cn("grid size-10 shrink-0 place-items-center rounded-xl", incoming ? "bg-income/10 text-income" : "bg-primary/10 text-primary")}>
          <Repeat className="size-5" />
        </span>
        <span className="min-w-0 flex-1">
          <span className="block font-medium wrap-anywhere">{rule.description}</span>
          <span className={cn("block font-bold", incoming ? "text-income" : "text-expense")}>
            {formatSigned(rule.amount, rule.walletCurrency ?? "", incoming)}
          </span>
          <span className="block text-xs text-muted">{[frequencyLabel(rule.frequency), systemName(rule.categoryName ?? ""), rule.walletName].filter(Boolean).join(" • ")}</span>
          <span className="block text-xs text-muted">
            {rule.isActive ? t(`Lần tới: ${formatDay(dayKey(new Date(rule.nextRunDate)))}`, en`Next: ${formatDay(dayKey(new Date(rule.nextRunDate)))}`) : t("Đã dừng", "Stopped")}
          </span>
        </span>
      </button>
    </li>
  )
}

export function RecurringPage() {
  const query = useRecurring()
  const [editing, setEditing] = useState<{ rule?: RecurringRule } | null>(null)

  return (
    <>
      <PageHeader title={t("Giao dịch định kỳ", "Recurring transactions")}>
        <Button className="h-11" onClick={() => setEditing({})}>
          <Plus /> {t("Thêm định kỳ", "Add recurring")}
        </Button>
      </PageHeader>
      <QueryView query={query}>
        {(rules) =>
          rules.length === 0 ? (
            <Card>
              <Empty>
                {t("Chưa có giao dịch định kỳ. Tạo cho những khoản lặp lại như tiền nhà, lương, phí thuê bao; tới hạn là hệ thống tự ghi giao dịch.", "No recurring transactions yet. Create them for things that repeat, like rent, salary or subscriptions, and they're recorded automatically when due.")}
              </Empty>
            </Card>
          ) : (
            <ul className="grid gap-4 sm:grid-cols-2 xl:grid-cols-3">
              {rules.map((rule) => (
                <RuleCard key={rule.id} rule={rule} onEdit={() => setEditing({ rule })} />
              ))}
            </ul>
          )
        }
      </QueryView>
      {editing && <RuleDialog isBill={false} existing={editing.rule} onClose={() => setEditing(null)} />}
    </>
  )
}
