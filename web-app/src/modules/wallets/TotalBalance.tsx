"use client"

import { QueryView } from "@/shared/components/states"
import { en, plural, t } from "@/shared/lib/i18n"
import { guessCurrency } from "@/shared/utils/currency"
import { formatMoney } from "@/shared/utils/money"
import { useWalletSummary } from "./wallets.api"

/** Mỗi loại tiền một dòng: không có tỉ giá thì không cộng chung được. */
export function TotalBalance() {
  const query = useWalletSummary()
  return (
    <QueryView query={query} rows={1}>
      {({ totals, excludedWalletCount }) => (
        <div className="flex flex-col gap-1">
          {totals.length === 0 && <p className="text-3xl font-bold">{formatMoney(0, guessCurrency())}</p>}
          {totals.slice(0, 1).map((item) => (
            <p key={item.currency} className="text-3xl font-bold wrap-anywhere">
              {formatMoney(item.total, item.currency)}
            </p>
          ))}
          <p className="text-sm text-muted">
            {t("Tổng số dư", "Total balance")}
            {excludedWalletCount > 0 &&
              ` (${t(`chưa gồm ${excludedWalletCount} ví không tính vào tổng`, en`excluding ${plural(excludedWalletCount, "hidden wallet")}`)})`}
          </p>
          {totals.length > 1 && (
            <p className="text-sm text-muted">
              {totals
                .slice(1)
                .map((item) => formatMoney(item.total, item.currency))
                .join("  •  ")}
            </p>
          )}
        </div>
      )}
    </QueryView>
  )
}
