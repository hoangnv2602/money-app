"use client"

import { toast } from "sonner"
import { ConfirmDialog } from "@/shared/components/ConfirmDialog"
import { en, t } from "@/shared/lib/i18n"
import { useLeaveWallet } from "./sharing.api"

export function LeaveDialog({ wallet, onClose }: { wallet: { id: string; name: string }; onClose: () => void }) {
  const leave = useLeaveWallet()
  return (
    <ConfirmDialog
      title={t("Rời ví này?", "Leave this wallet?")}
      message={t(`Bạn sẽ không còn thấy ví ${wallet.name}. Những giao dịch bạn đã ghi vẫn ở lại trong ví.`, en`You'll no longer see ${wallet.name}. Transactions you recorded stay in the wallet.`)}
      action={t("Rời ví", "Leave wallet")}
      danger
      pending={leave.isPending}
      error={leave.error}
      onConfirm={() =>
        leave.mutate(wallet.id, {
          onSuccess: () => {
            toast.success(t("Đã rời ví.", "You left the wallet."))
            onClose()
          },
        })
      }
      onClose={onClose}
    />
  )
}
