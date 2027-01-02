"use client"

import { ArrowDown, ArrowUp, LogOut, Pencil, Plus, Scale, UserPlus } from "lucide-react"
import Link from "next/link"
import { useState, type ReactNode } from "react"
import { toast } from "sonner"
import { Invitations, LeaveDialog, ShareDialog } from "@/modules/sharing"
import { Empty, ProgressBar, QueryView } from "@/shared/components/states"
import { PageHeader } from "@/shared/components/PageHeader"
import { errorMessage } from "@/shared/lib/http"
import { en, t } from "@/shared/lib/i18n"
import { Button } from "@/shared/ui/button"
import { OptionMenu } from "@/shared/ui/menu"
import { formatMoney } from "@/shared/utils/money"
import { formatDay } from "@/shared/utils/month"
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
    wallet.isDefault && t("Mặc định", "Default"),
    !wallet.isActive && t("Đã lưu trữ", "Archived"),
    isShared(wallet) && t(`Của ${wallet.ownerName ?? "người khác"}`, en`From ${wallet.ownerName ?? t("người khác", "someone else")}`),
    isShared(wallet) && (wallet.sharePermission === 1 ? t("chỉ xem", "view only") : t("được ghi", "can record")),
  ].filter(Boolean)

  return (
    <div className="relative min-w-0">
    <Link
      href={`/transactions?walletId=${wallet.id}`}
      className="flex h-full min-w-0 flex-col gap-3 rounded-2xl bg-card p-5 shadow-card transition hover:ring-2 hover:ring-primary/40"
    >
      <span className="flex items-center gap-3">
        <WalletIcon wallet={wallet} className="size-11" />
        <span className="min-w-0 flex-1 pe-8">
          <span className="block truncate font-bold">{wallet.name}</span>
          <span className="block wrap-anywhere">{formatMoney(wallet.balance, wallet.currency)}</span>
        </span>
      </span>
      {wallet.targetAmount != null && (
        <span className="flex flex-col gap-1.5">
          <ProgressBar percent={wallet.progressPercent ?? 0} color={wallet.color} label={t(`Mục tiêu ${wallet.name}`, en`${wallet.name} goal`)} />
          <span className="text-xs text-muted">{t(`${Math.round(wallet.progressPercent ?? 0)}% của ${formatMoney(wallet.targetAmount, wallet.currency)}`, en`${Math.round(wallet.progressPercent ?? 0)}% of ${formatMoney(wallet.targetAmount, wallet.currency)}`)}</span>
        </span>
      )}
      {wallet.creditLimit != null && (
        <span className="text-xs text-muted">
          {t(
            `Còn dùng được ${formatMoney(wallet.availableCredit ?? 0, wallet.currency)} / ${formatMoney(wallet.creditLimit, wallet.currency)}`,
            en`${formatMoney(wallet.availableCredit ?? 0, wallet.currency)} of ${formatMoney(wallet.creditLimit, wallet.currency)} available`,
          )}
          {wallet.nextDueDate && `, ${t(`hạn trả tới ${formatDay(wallet.nextDueDate)}`, en`next due ${formatDay(wallet.nextDueDate)}`)}`}
        </span>
      )}
      {notes.length > 0 && <span className="text-xs text-muted">{notes.join(" • ")}</span>}
    </Link>
    <span className="absolute top-3 end-2">
      <OptionMenu
        label={t(`Tuỳ chọn cho ví ${wallet.name}`, en`Options for ${wallet.name}`)}
        options={
          isShared(wallet)
            ? [{ label: t("Rời ví này", "Leave this wallet"), icon: <LogOut />, danger: true, onSelect: () => onAction(wallet, "leave") }]
            : [
                { label: t("Sửa ví", "Edit wallet"), icon: <Pencil />, onSelect: () => onAction(wallet, "edit") },
                { label: t("Điều chỉnh số dư", "Balance adjustment"), icon: <Scale />, onSelect: () => onAction(wallet, "adjust") },
                { label: t("Chia sẻ ví", "Share wallet"), icon: <UserPlus />, onSelect: () => onAction(wallet, "share") },
                ...(onSwap && before ? [{ label: t("Đưa lên trước", "Move forward"), icon: <ArrowUp />, onSelect: () => onSwap(wallet, before) }] : []),
                ...(onSwap && after ? [{ label: t("Đưa ra sau", "Move back"), icon: <ArrowDown />, onSelect: () => onSwap(wallet, after) }] : []),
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
      <PageHeader title={t("Ví của tôi", "My wallets")}>
        {actions}
        <Button className="h-11" onClick={() => setTarget({ action: "edit" })}>
          <Plus /> {t("Thêm ví", "Add wallet")}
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
                {own.length === 0 && <Empty>{t("Chưa có ví nào. Bấm Thêm ví để tạo ví đầu tiên.", "No wallets yet. Click Add wallet to create your first one.")}</Empty>}
                <Group title={t("Tính vào tổng", "Included in the total")} wallets={active.filter((wallet) => !wallet.excludeFromTotal)} onAction={act} onSwap={swap} />
                <Group title={t("Không tính vào tổng", "Not included in the total")} wallets={active.filter((wallet) => wallet.excludeFromTotal)} onAction={act} onSwap={swap} />
                <Group title={t("Ví người khác chia sẻ", "Wallets shared by others")} wallets={wallets.filter(isShared)} onAction={act} />
                <Group title={t("Đã lưu trữ", "Archived")} wallets={own.filter((wallet) => !wallet.isActive)} onAction={act} />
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
