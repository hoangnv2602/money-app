"use client"

import { Plus } from "lucide-react"
import { useState } from "react"
import { PageHeader } from "@/shared/components/PageHeader"
import { Card, Empty, ProgressBar, QueryView } from "@/shared/components/states"
import { en, plural, t } from "@/shared/lib/i18n"
import { Button } from "@/shared/ui/button"
import { formatMoney } from "@/shared/utils/money"
import { isShared, useWallets, WalletType, type Wallet } from "./wallets.api"
import { WalletDialog } from "./WalletDialog"
import { WalletIcon } from "./WalletIcon"

/** Trùng số với `GoalStatus` bên api/. */
const STATUS: Record<number, { label: string; className: string; color: string }> = {
  1: { label: t("Đang thực hiện", "In progress"), className: "bg-primary/10 text-primary", color: "var(--primary)" },
  2: { label: t("Hoàn thành", "Completed"), className: "bg-income/10 text-income", color: "var(--income)" },
  3: { label: t("Quá hạn", "Overdue"), className: "bg-expense/10 text-expense", color: "var(--expense)" },
}

function hintOf(goal: Wallet): string {
  if (goal.goalStatus === 2) return t("Đã đạt mục tiêu", "Goal reached")
  const days = goal.daysLeft
  return [
    t(`còn thiếu ${formatMoney(goal.remainingAmount ?? 0, goal.currency)}`, en`${formatMoney(goal.remainingAmount ?? 0, goal.currency)} to go`),
    days != null && (days < 0 ? t(`quá hạn ${-days} ngày`, en`${plural(-days, "day")} overdue`) : t(`còn ${days} ngày`, en`${plural(days, "day")} left`)),
    goal.monthlyContributionNeeded != null && t(`cần ${formatMoney(goal.monthlyContributionNeeded, goal.currency)}/tháng`, en`${formatMoney(goal.monthlyContributionNeeded, goal.currency)} a month needed`),
  ]
    .filter(Boolean)
    .join(" • ")
}

const GoalCard = ({ goal, onEdit }: { goal: Wallet; onEdit: () => void }) => {
  const status = STATUS[goal.goalStatus ?? 1]
  return (
    <li>
      <button type="button" onClick={onEdit} className="flex h-full w-full flex-col gap-3 rounded-2xl bg-card p-5 text-start shadow-card transition hover:ring-2 hover:ring-primary/40">
        <span className="flex w-full items-center gap-3">
          <WalletIcon wallet={goal} />
          <span className="min-w-0 flex-1 truncate font-medium">{goal.name}</span>
          <span className={`shrink-0 rounded-full px-2.5 py-1 text-xs font-bold ${status.className}`}>{status.label}</span>
        </span>
        <span className="w-full">
          <ProgressBar percent={goal.progressPercent ?? 0} color={status.color} label={t(`Tiến độ ${goal.name}`, en`${goal.name} progress`)} />
        </span>
        <span className="flex w-full flex-wrap justify-between gap-x-3 text-sm">
          <span>
            <b>{formatMoney(goal.balance, goal.currency)}</b> / {formatMoney(goal.targetAmount ?? 0, goal.currency)}
          </span>
          <b>{Math.round(goal.progressPercent ?? 0)}%</b>
        </span>
        <span className="text-xs text-muted first-letter:uppercase">{hintOf(goal)}</span>
      </button>
    </li>
  )
}

/** Mục tiêu chính là ví tiết kiệm có đặt số tiền cần đạt, nên sửa mục tiêu là sửa ví. */
export function GoalsPage() {
  const query = useWallets()
  const [editing, setEditing] = useState<{ wallet?: Wallet } | null>(null)

  return (
    <>
      <PageHeader title={t("Mục tiêu tiết kiệm", "Savings goals")}>
        <Button className="h-11" onClick={() => setEditing({})}>
          <Plus /> {t("Thêm mục tiêu", "Add goal")}
        </Button>
      </PageHeader>
      <QueryView query={query}>
        {(wallets) => {
          const goals = wallets.filter((wallet) => !isShared(wallet) && wallet.isActive && wallet.targetAmount != null)
          return goals.length === 0 ? (
            <Card>
              <Empty>
                {t("Chưa có mục tiêu nào. Một mục tiêu là một ví tiết kiệm có đặt số tiền cần đạt; bỏ tiền vào ví đó là mục tiêu tự tăng.", "No goals yet. A goal is a savings wallet with a target amount; put money in that wallet and the goal grows by itself.")}
              </Empty>
            </Card>
          ) : (
            <ul className="grid gap-4 sm:grid-cols-2 xl:grid-cols-3">
              {goals.map((goal) => (
                <GoalCard key={goal.id} goal={goal} onEdit={() => setEditing({ wallet: goal })} />
              ))}
            </ul>
          )
        }}
      </QueryView>
      {editing && <WalletDialog existing={editing.wallet} initialType={WalletType.Savings} onClose={() => setEditing(null)} />}
    </>
  )
}
