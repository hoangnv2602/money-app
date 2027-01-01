"use client"

import { ArrowLeft, Bell } from "lucide-react"
import Link from "next/link"
import { useSearchParams } from "next/navigation"
import { useState } from "react"
import { useCategories } from "@/modules/categories"
import { ReminderDialog } from "@/modules/reminders"
import { TransactionList, useTransactionDialog } from "@/modules/transactions"
import { PageHeader } from "@/shared/components/PageHeader"
import { Card, Empty, QueryView } from "@/shared/components/states"
import { en, t } from "@/shared/lib/i18n"
import { TransactionType } from "@/shared/lib/transactionType"
import { Button } from "@/shared/ui/button"
import { formatMoney } from "@/shared/utils/money"
import { RenamePerson } from "./RenamePerson"
import { dueLabel, keyOf, useDebtBook, useDebtTransactions, type Debt } from "./debts.api"

function Balance({ debt }: { debt: Debt }) {
  const { openNew } = useTransactionDialog()
  const { data: categories } = useCategories()
  const [reminding, setReminding] = useState(false)
  const theyOwe = debt.net > 0
  const amount = Math.abs(debt.net)
  const text = formatMoney(amount, debt.currency)

  const settle = () => {
    const type = theyOwe ? TransactionType.Debt : TransactionType.DebtOut
    openNew({
      title: theyOwe ? t("Ghi thu nợ", "Record collection") : t("Ghi trả nợ", "Record repayment"),
      tab: "debt",
      walletId: debt.walletId,
      amount,
      counterparty: debt.name,
      // Danh mục có sẵn chỉ nhận ra được bằng tên. Không thấy thì để người dùng tự chọn.
      categoryId: categories?.find((c) => c.isSystem && c.transactionType === type && c.name === (theyOwe ? "Thu nợ" : "Trả nợ"))?.id,
    })
  }

  return (
    <Card className="order-first flex flex-col gap-1 lg:sticky lg:top-8 lg:order-last">
      <p className="text-sm text-muted">{debt.net === 0 ? t("Đã trả xong", "Settled") : theyOwe ? t("Còn nợ mình", "Owes me") : t("Mình còn nợ", "I owe")}</p>
      <p className={`text-2xl font-bold wrap-anywhere ${debt.net === 0 ? "text-muted" : theyOwe ? "text-income" : "text-expense"}`}>{text}</p>
      {debt.dueDate && <p className={`text-xs ${(debt.daysUntilDue ?? 0) <= 0 ? "text-expense" : "text-muted"}`}>{dueLabel(debt)}</p>}
      {debt.net !== 0 && (
        <div className="mt-3 flex flex-wrap gap-2">
          <Button className="flex-1" disabled={!categories} onClick={settle}>
            {theyOwe ? t("Ghi thu nợ", "Record collection") : t("Ghi trả nợ", "Record repayment")}
          </Button>
          <Button variant="outline" className="flex-1" onClick={() => setReminding(true)}>
            <Bell /> {t("Đặt nhắc", "Set reminder")}
          </Button>
        </div>
      )}
      {reminding && (
        <ReminderDialog
          initialTitle={theyOwe ? t(`Thu nợ ${debt.name}: ${text}`, en`Collect from ${debt.name}: ${text}`) : t(`Trả nợ ${debt.name}: ${text}`, en`Repay ${debt.name}: ${text}`)}
          initialDay={debt.dueDate?.slice(0, 10)}
          onClose={() => setReminding(false)}
        />
      )}
    </Card>
  )
}

export function DebtPersonPage() {
  const params = useSearchParams()
  const name = params.get("name") ?? ""
  const currency = params.get("currency") ?? ""
  const book = useDebtBook()
  const query = useDebtTransactions(name, currency)
  const debt = name ? book.data?.debts.find((item) => item.currency === currency && keyOf(item.name) === keyOf(name)) : undefined

  return (
    <>
      <Link href="/debts" className="mb-3 inline-flex items-center gap-1.5 text-sm text-muted hover:text-foreground">
        <ArrowLeft className="size-4" /> {t("Sổ nợ", "Debt book")}
      </Link>
      <PageHeader title={name || t("Chưa ghi tên", "No name")}>{name && <RenamePerson name={name} currency={currency} />}</PageHeader>
      <div className="grid items-start gap-6 lg:grid-cols-[minmax(0,1fr)_20rem]">
        <div className="min-w-0">
          {!name && <p className="mb-3 text-sm text-muted">{t("Bấm vào từng khoản để thêm tên, khi đó nó mới được tính vào sổ nợ.", "Open each item to add a name so it counts in the debt book.")}</p>}
          <QueryView query={query}>
            {(items) =>
              items.length === 0 ? (
                <Card>
                  <Empty>{t("Không còn khoản nào ở đây.", "Nothing left here.")}</Empty>
                </Card>
              ) : (
                <>
                  <TransactionList items={items} />
                  {items.some((tx) => new Date(tx.transactionDate) > new Date()) && (
                    <p className="mt-3 text-xs text-muted">{t("Khoản ghi trước cho những ngày tới chưa tính vào số còn nợ.", "Transactions dated in the future aren't counted in the balance yet.")}</p>
                  )}
                </>
              )
            }
          </QueryView>
        </div>
        {debt && <Balance debt={debt} />}
      </div>
    </>
  )
}
