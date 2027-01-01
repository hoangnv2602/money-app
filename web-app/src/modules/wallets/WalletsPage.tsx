"use client"

import { ArrowDown, ArrowUp, LogOut, Pencil, Plus, Scale, UserPlus } from "lucide-react"
import Link from "next/link"
import { useState, type ReactNode } from "react"
import { toast } from "sonner"
import { Invitations, LeaveDialog, ShareDialog } from "@/modules/sharing"
import { Empty, ProgressBar, QueryView } from "@/shared/components/states"
import { PageHeader } from "@/shared/components/PageHeader"
import { errorMessage } from "@/shared/lib/http"
import { Button } from "@/shared/ui/button"
import { OptionMenu } from "@/shared/ui/menu"
import { formatMoney } from "@/shared/utils/money"
import { isShared, useReorderWallets, useWallets, type Wallet } from "./wallets.api"
import { TotalBalance } from "./TotalBalance"
import { AdjustBalanceDialog } from "./AdjustBalanceDialog"
import { WalletDialog } from "./WalletDialog"
import { WalletIcon } from "./WalletIcon"

type Action = "edit" | "adjust" | "share" | "leave"
type OnAction = (wallet: Wallet, action: Action) => void
/** Đổi chỗ hai ví cạnh nhau trong cùng nhóm. */
type OnSwap = (wallet: Wallet, other: Wallet) => void

function WalletCard({ wallet, onAction, before, after, onSwap }: { wallet: Wallet; onAction: OnAction; before?: Wallet; after?: Wallet; onSwap?: OnSwap }) {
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
    <span className="absolute top-3 right-2">
      <OptionMenu
        label={`Tuỳ chọn cho ví ${wallet.name}`}
        options={
          isShared(wallet)
            ? [{ label: "Rời ví này", icon: <LogOut />, danger: true, onSelect: () => onAction(wallet, "leave") }]
            : [
                { label: "Sửa ví", icon: <Pencil />, onSelect: () => onAction(wallet, "edit") },
                { label: "Điều chỉnh số dư", icon: <Scale />, onSelect: () => onAction(wallet, "adjust") },
                { label: "Chia sẻ ví", icon: <UserPlus />, onSelect: () => onAction(wallet, "share") },
                ...(onSwap && before ? [{ label: "Đưa lên trước", icon: <ArrowUp />, onSelect: () => onSwap(wallet, before) }] : []),
                ...(onSwap && after ? [{ label: "Đưa ra sau", icon: <ArrowDown />, onSelect: () => onSwap(wallet, after) }] : []),
              ]
        }
      />
    </span>
    </div>
  )
}

const Group = ({ title, wallets, onAction, onSwap }: { title: string; wallets: Wallet[]; onAction: OnAction; onSwap?: OnSwap }) =>
  wallets.length > 0 && (
    <section className="flex flex-col gap-2.5">
      <h2 className="text-xs font-bold tracking-wide text-muted uppercase">{title}</h2>
      <div className="grid gap-4 sm:grid-cols-2 xl:grid-cols-3">
        {wallets.map((wallet, index) => (
          <WalletCard key={wallet.id} wallet={wallet} onAction={onAction} before={wallets[index - 1]} after={wallets[index + 1]} onSwap={onSwap} />
        ))}
      </div>
    </section>
  )

/** `actions` do trang đưa vào: nút chuyển tiền thuộc module giao dịch, mà module đó lại dùng module này. */
export function WalletsPage({ actions }: { actions?: ReactNode }) {
  const query = useWallets()
  const [target, setTarget] = useState<{ wallet?: Wallet; action: Action } | null>(null)
  const act: OnAction = (wallet, action) => setTarget({ wallet, action })
  const close = () => setTarget(null)
  const reorder = useReorderWallets()
  return (
    <>
      <PageHeader title="Ví của tôi">
        {actions}
        <Button className="h-11" onClick={() => setTarget({ action: "edit" })}>
          <Plus /> Thêm ví
        </Button>
      </PageHeader>
      <div className="flex flex-col gap-6">
        <Invitations />
        <TotalBalance />
        <QueryView query={query}>
          {(wallets) => {
            const own = wallets.filter((wallet) => !isShared(wallet))
            const active = own.filter((wallet) => wallet.isActive)
            const swap: OnSwap = (wallet, other) => {
              if (reorder.isPending) return
              const moved = active.map((item) => (item.id === wallet.id ? other : item.id === other.id ? wallet : item))
              reorder.mutate(moved, { onError: (error) => toast.error(errorMessage(error)) })
            }
            return (
              <>
                {own.length === 0 && <Empty>Chưa có ví nào. Bấm Thêm ví để tạo ví đầu tiên.</Empty>}
                <Group title="Tính vào tổng" wallets={active.filter((wallet) => !wallet.excludeFromTotal)} onAction={act} onSwap={swap} />
                <Group title="Không tính vào tổng" wallets={active.filter((wallet) => wallet.excludeFromTotal)} onAction={act} onSwap={swap} />
                <Group title="Ví người khác chia sẻ" wallets={wallets.filter(isShared)} onAction={act} />
                <Group title="Đã lưu trữ" wallets={own.filter((wallet) => !wallet.isActive)} onAction={act} />
              </>
            )
          }}
        </QueryView>
      </div>
      {target?.action === "edit" && <WalletDialog existing={target.wallet} onClose={close} />}
      {target?.action === "adjust" && target.wallet && <AdjustBalanceDialog wallet={target.wallet} onClose={close} />}
      {target?.action === "share" && target.wallet && <ShareDialog wallet={target.wallet} onClose={close} />}
      {target?.action === "leave" && target.wallet && <LeaveDialog wallet={target.wallet} onClose={close} />}
    </>
  )
}
