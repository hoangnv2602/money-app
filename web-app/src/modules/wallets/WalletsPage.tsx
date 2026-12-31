"use client"

import { Plus } from "lucide-react"
import Link from "next/link"
import { useState, type ReactNode } from "react"
import { EditButton } from "@/shared/components/FormDialog"
import { Empty, ProgressBar, QueryView } from "@/shared/components/states"
import { PageHeader } from "@/shared/components/PageHeader"
import { Button } from "@/shared/ui/button"
import { formatMoney } from "@/shared/utils/money"
import { isShared, useWallets, type Wallet } from "./wallets.api"
import { TotalBalance } from "./TotalBalance"
import { WalletDialog } from "./WalletDialog"
import { WalletIcon } from "./WalletIcon"

function WalletCard({ wallet, onEdit }: { wallet: Wallet; onEdit: (wallet: Wallet) => void }) {
  const notes = [
    wallet.isDefault && "Mặc định",
    !wallet.isActive && "Đã lưu trữ",
    isShared(wallet) && `Của ${wallet.ownerName ?? "người khác"}, ${wallet.sharePermission === 1 ? "chỉ xem" : "được ghi"}`,
  ].filter(Boolean)

  return (
    <div className="relative min-w-0">
    <Link
      href={`/transactions?walletId=${wallet.id}`}
      className="flex h-full min-w-0 flex-col gap-3 rounded-2xl bg-card p-5 shadow-card transition hover:ring-2 hover:ring-primary/40"
    >
      <span className="flex items-center gap-3">
        <WalletIcon wallet={wallet} solid />
        <span className="min-w-0 flex-1 pr-8">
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
      {wallet.creditLimit != null && (
        <span className="text-xs text-muted">
          Còn dùng được {formatMoney(wallet.availableCredit ?? 0, wallet.currency)} / {formatMoney(wallet.creditLimit, wallet.currency)}
          {wallet.nextDueDate && `, hạn trả tới ${wallet.nextDueDate.split("-").reverse().join("/")}`}
        </span>
      )}
      {notes.length > 0 && <span className="text-xs text-muted">{notes.join(" • ")}</span>}
    </Link>
    {!isShared(wallet) && (
      <span className="absolute top-3 right-3">
        <EditButton label={`Sửa ví ${wallet.name}`} onClick={() => onEdit(wallet)} />
      </span>
    )}
    </div>
  )
}

const Group = ({ title, wallets, onEdit }: { title: string; wallets: Wallet[]; onEdit: (wallet: Wallet) => void }) =>
  wallets.length > 0 && (
    <section className="flex flex-col gap-2.5">
      <h2 className="text-xs font-bold tracking-wide text-muted uppercase">{title}</h2>
      <div className="grid gap-4 sm:grid-cols-2 xl:grid-cols-3">
        {wallets.map((wallet) => (
          <WalletCard key={wallet.id} wallet={wallet} onEdit={onEdit} />
        ))}
      </div>
    </section>
  )

/** `actions` do trang đưa vào: nút chuyển tiền thuộc module giao dịch, mà module đó lại dùng module này. */
export function WalletsPage({ actions }: { actions?: ReactNode }) {
  const query = useWallets()
  const [editing, setEditing] = useState<{ wallet?: Wallet } | null>(null)
  const edit = (wallet: Wallet) => setEditing({ wallet })
  return (
    <>
      <PageHeader title="Ví của tôi">
        {actions}
        <Button className="h-11" onClick={() => setEditing({})}>
          <Plus /> Thêm ví
        </Button>
      </PageHeader>
      <div className="flex flex-col gap-6">
        <TotalBalance />
        <QueryView query={query}>
          {(wallets) => {
            const own = wallets.filter((wallet) => !isShared(wallet))
            const active = own.filter((wallet) => wallet.isActive)
            return (
              <>
                {own.length === 0 && <Empty>Chưa có ví nào. Bấm Thêm ví để tạo ví đầu tiên.</Empty>}
                <Group title="Tính vào tổng" wallets={active.filter((wallet) => !wallet.excludeFromTotal)} onEdit={edit} />
                <Group title="Không tính vào tổng" wallets={active.filter((wallet) => wallet.excludeFromTotal)} onEdit={edit} />
                <Group title="Ví người khác chia sẻ" wallets={wallets.filter(isShared)} onEdit={edit} />
                <Group title="Đã lưu trữ" wallets={own.filter((wallet) => !wallet.isActive)} onEdit={edit} />
              </>
            )
          }}
        </QueryView>
      </div>
      {editing && <WalletDialog existing={editing.wallet} onClose={() => setEditing(null)} />}
    </>
  )
}
