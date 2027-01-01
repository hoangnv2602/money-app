"use client"

import { toast } from "sonner"
import { useTransactionDialog } from "@/modules/transactions"
import { PageHeader } from "@/shared/components/PageHeader"
import { Card, Empty, QueryView } from "@/shared/components/states"
import { errorMessage } from "@/shared/lib/http"
import { LOCALE, t } from "@/shared/lib/i18n"
import { Button } from "@/shared/ui/button"
import { cn } from "@/shared/utils/cn"
import { formatSigned } from "@/shared/utils/money"
import { useBankTransactions, useSkipBankTransaction } from "./bank.api"
import { BankLinks } from "./BankLinks"

const dateFormat = new Intl.DateTimeFormat(LOCALE, { dateStyle: "short", timeStyle: "short" })

/** Các khoản ngân hàng báo, chờ ghi vào sổ hoặc bỏ qua. */
export function BankPage() {
  const query = useBankTransactions()
  const skip = useSkipBankTransaction()
  const { openNew } = useTransactionDialog()

  return (
    <>
      <PageHeader title={t("Giao dịch từ ngân hàng", "Transactions from your bank")} />
      <div className="grid items-start gap-6 xl:grid-cols-[minmax(0,1fr)_26rem]">
        <Card className="p-2">
          <QueryView query={query}>
            {(items) =>
              items.length === 0 ? (
                <Empty>{t("Không có khoản nào chờ ghi. Khi ngân hàng báo tiền vào hoặc ra, khoản đó hiện ở đây để bạn xác nhận.", "Nothing is waiting. When your bank reports money in or out, it appears here for you to confirm.")}</Empty>
              ) : (
                <ul className="divide-y">
                  {items.map((item) => (
                    <li key={item.id} className="flex flex-wrap items-center gap-3 p-3">
                      <span className="min-w-48 flex-1">
                        <span className="flex flex-wrap items-baseline justify-between gap-x-3">
                          <span className="text-sm font-medium">{item.walletName}</span>
                          <span className={cn("text-sm font-bold", item.isIncome ? "text-income" : "text-expense")}>
                            {formatSigned(item.amount, "VND", item.isIncome)}
                          </span>
                        </span>
                        <span className="block text-xs text-muted">
                          {item.bankName} • {dateFormat.format(new Date(item.occurredAt))}
                        </span>
                        {item.content && <span className="line-clamp-2 text-xs wrap-anywhere text-muted">{item.content}</span>}
                      </span>
                      <span className="ms-auto flex gap-2">
                        <Button
                          variant="outline"
                          disabled={skip.isPending}
                          onClick={() => skip.mutate(item.id, { onError: (error) => toast.error(errorMessage(error)) })}
                        >
                          {t("Bỏ qua", "Skip")}
                        </Button>
                        <Button
                          onClick={() =>
                            openNew({
                              title: t("Ghi khoản từ ngân hàng", "Record a bank transaction"),
                              tab: item.isIncome ? "income" : "expense",
                              walletId: item.walletId,
                              amount: item.amount,
                              note: item.content,
                              date: item.occurredAt,
                              bankTransactionId: item.id,
                            })
                          }
                        >
                          {t("Ghi vào sổ", "Record")}
                        </Button>
                      </span>
                    </li>
                  ))}
                </ul>
              )
            }
          </QueryView>
        </Card>
        <BankLinks />
      </div>
    </>
  )
}
