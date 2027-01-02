"use client"

import { ChevronRight, Plus } from "lucide-react"
import Link from "next/link"
import { AppIcon } from "@/modules/categories"
import { useTransactionDialog } from "@/modules/transactions"
import { PageHeader } from "@/shared/components/PageHeader"
import { Card, Empty, QueryView, Section } from "@/shared/components/states"
import { en, plural, t } from "@/shared/lib/i18n"
import { withQuery } from "@/shared/lib/query"
import { Button } from "@/shared/ui/button"
import { cn } from "@/shared/utils/cn"
import { formatMoney } from "@/shared/utils/money"
import { dueLabel, useDebtBook, type Debt } from "./debts.api"

const Row = ({ debt, tone }: { debt: Debt; tone: string }) => {
  const due = dueLabel(debt)
  return (
    <li>
      <Link
        href={withQuery("/debts/person", { name: debt.name, currency: debt.currency })}
        className="flex items-center gap-3 rounded-xl px-3 py-2.5 hover:bg-subtle"
      >
        <span aria-hidden className="grid size-10 shrink-0 place-items-center rounded-full bg-primary/10 font-bold text-primary uppercase">
          {debt.name.charAt(0)}
        </span>
        <span className="min-w-0 flex-1">
          <span className="block truncate text-sm font-medium">{debt.name}</span>
          {due && <span className={cn("block text-xs", (debt.daysUntilDue ?? 0) <= 0 ? "text-expense" : "text-muted")}>{due}</span>}
        </span>
        <span className={cn("shrink-0 text-sm font-bold", tone)}>{formatMoney(Math.abs(debt.net), debt.currency)}</span>
      </Link>
    </li>
  )
}

export function DebtsPage() {
  const query = useDebtBook()
  const { openNew } = useTransactionDialog()

  return (
    <>
      <PageHeader title={t("Sổ nợ", "Debt book")}>
        <Button className="h-11" onClick={() => openNew({ tab: "debt" })}>
          <Plus /> {t("Ghi khoản vay nợ", "Add debt")}
        </Button>
      </PageHeader>
      <QueryView query={query}>
        {({ debts, totals, unnamedCount }) => (
          <div className="grid items-start gap-6 lg:grid-cols-[minmax(0,1fr)_20rem]">
            <div className="flex min-w-0 flex-col gap-6">
              {debts.length === 0 && (
                <Card>
                  <Empty>
                    {t("Chưa có khoản vay nợ nào. Ghi một khoản cho vay hoặc đi vay kèm tên người, sổ sẽ theo dõi còn lại bao nhiêu.", "No debts yet. Record money you lend or borrow with the person's name, and the debt book tracks what's left.")}
                  </Empty>
                </Card>
              )}
              {[
                { title: t("Người khác nợ mình", "Owed to me"), items: debts.filter((debt) => debt.net > 0), tone: "text-income" },
                { title: t("Mình nợ người khác", "I owe others"), items: debts.filter((debt) => debt.net < 0), tone: "text-expense" },
                { title: t("Đã trả xong", "Settled"), items: debts.filter((debt) => debt.net === 0), tone: "text-muted" },
              ]
                .filter((group) => group.items.length > 0)
                .map((group) => (
                  <Section key={group.title} title={group.title}>
                    <Card className="p-2">
                      <ul>
                        {group.items.map((debt) => (
                          <Row key={`${debt.name}-${debt.currency}`} debt={debt} tone={group.tone} />
                        ))}
                      </ul>
                    </Card>
                  </Section>
                ))}
              {unnamedCount > 0 && (
                <Link href="/debts/person" className="flex items-center gap-3 rounded-2xl bg-warning/10 p-4 hover:bg-warning/15">
                  <AppIcon name="person" className="size-9" />
                  <span className="min-w-0 flex-1">
                    <span className="block text-sm font-bold">{t(`${unnamedCount} khoản chưa ghi tên người`, en`${plural(unnamedCount, "item")} without a name`)}</span>
                    <span className="block text-xs text-muted">{t("Thêm tên để khoản này được tính vào sổ nợ", "Add a name so it counts in the debt book")}</span>
                  </span>
                  <ChevronRight aria-hidden className="size-4 text-muted" />
                </Link>
              )}
            </div>
            {debts.length > 0 && (
              <Card className="order-first flex flex-col gap-4 lg:sticky lg:top-8 lg:order-last">
                {/* Mỗi loại tiền một cụm: cộng USD với VND ra con số vô nghĩa. */}
                {totals.map((total) => (
                  <dl key={total.currency} className="flex flex-col gap-1.5 text-sm">
                    <div className="flex flex-wrap justify-between gap-x-3">
                      <dt className="text-muted">{t("Người khác nợ mình", "Owed to me")}</dt>
                      <dd className="font-bold text-income">{formatMoney(total.owedToMe, total.currency)}</dd>
                    </div>
                    <div className="flex flex-wrap justify-between gap-x-3">
                      <dt className="text-muted">{t("Mình nợ người khác", "I owe others")}</dt>
                      <dd className="font-bold text-expense">{formatMoney(total.iOwe, total.currency)}</dd>
                    </div>
                  </dl>
                ))}
                <p className="text-xs text-muted">
                  {t("Số còn nợ tính từ các giao dịch Vay/Nợ có ghi tên. Khi trả bớt, ghi thêm khoản thu nợ hoặc trả nợ cùng tên. Tiền lãi thì ghi thành khoản thu hoặc chi riêng.", "Balances come from Debt transactions that have a name. When some is paid back, record a collection or repayment with the same name. Record interest as separate income or expense.")}
                </p>
              </Card>
            )}
          </div>
        )}
      </QueryView>
    </>
  )
}
