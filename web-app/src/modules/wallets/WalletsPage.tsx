"use client"

import Link from "next/link"
import { Empty, ProgressBar, QueryView } from "@/shared/components/states"
import { PageHeader } from "@/shared/components/PageHeader"
import { formatMoney } from "@/shared/utils/money"
import { isShared, useWallets, type Wallet } from "./wallets.api"
import { TotalBalance } from "./TotalBalance"
import { WalletIcon } from "./WalletIcon"

function WalletCard({ wallet }: { wallet: Wallet }) {
  const notes = [
    wallet.isDefault && "Mặc định",
    !wallet.isActive && "Đã ẩn",
    isShared(wallet) && `Của ${wallet.ownerName ?? "người khác"}, ${wallet.sharePermission === 1 ? "chỉ xem" : "được ghi"}`,
  ].filter(Boolean)

  return (
    <Link
      href={`/transactions?walletId=${wallet.id}`}
      className="flex min-w-0 flex-col gap-3 rounded-2xl bg-card p-5 shadow-card transition hover:ring-2 hover:ring-primary/40"
    >
      <span className="flex items-center gap-3">
        <WalletIcon wallet={wallet} solid />
        <span className="min-w-0 flex-1">
          <span className="block truncate font-bold">{wallet.name}</span>
          <span className="block wrap-anywhere">{formatMoney(wallet.balance, wallet.currency)}</span>
        </span>
      </span>
      {wallet.targetAmount != null && (
        <span className="flex flex-col gap-1.5">
          <ProgressBar percent={wallet.progressPercent ?? 0} color={wallet.color} label={`Mục tiêu ${wallet.name}`} />
          <span className="text-xs text-muted">
            {Math.round(wallet.progressPercent ?? 0)}% của {formatMoney(wallet.targetAmount, wallet.currency)}
          </span>
        </span>
      )}
      {notes.length > 0 && <span className="text-xs text-muted">{notes.join(" • ")}</span>}
    </Link>
  )
}

const Group = ({ title, wallets }: { title: string; wallets: Wallet[] }) =>
  wallets.length > 0 && (
    <section className="flex flex-col gap-2.5">
      <h2 className="text-xs font-bold tracking-wide text-muted uppercase">{title}</h2>
      <div className="grid gap-4 sm:grid-cols-2 xl:grid-cols-3">
        {wallets.map((wallet) => (
          <WalletCard key={wallet.id} wallet={wallet} />
        ))}
      </div>
    </section>
  )

export function WalletsPage() {
  const query = useWallets()
  return (
    <>
      <PageHeader title="Ví của tôi" />
      <div className="flex flex-col gap-6">
        <TotalBalance />
        <QueryView query={query}>
          {(wallets) => {
            const own = wallets.filter((wallet) => !isShared(wallet))
            return (
              <>
                {own.length === 0 && <Empty>Chưa có ví nào. Hãy tạo ví đầu tiên trên app điện thoại.</Empty>}
                <Group title="Tính vào tổng" wallets={own.filter((wallet) => !wallet.excludeFromTotal)} />
                <Group title="Không tính vào tổng" wallets={own.filter((wallet) => wallet.excludeFromTotal)} />
                <Group title="Ví người khác chia sẻ" wallets={wallets.filter(isShared)} />
              </>
            )
          }}
        </QueryView>
      </div>
    </>
  )
}
