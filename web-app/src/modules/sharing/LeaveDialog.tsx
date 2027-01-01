"use client"

import { toast } from "sonner"
import { ConfirmDialog } from "@/shared/components/ConfirmDialog"
import { useLeaveWallet } from "./sharing.api"

export function LeaveDialog({ wallet, onClose }: { wallet: { id: string; name: string }; onClose: () => void }) {
  const leave = useLeaveWallet()
  return (
    <ConfirmDialog
      title="Rời ví này?"
      message={`Bạn sẽ không còn thấy ví ${wallet.name}. Những giao dịch bạn đã ghi vẫn ở lại trong ví.`}
      action="Rời ví"
      danger
      pending={leave.isPending}
      error={leave.error}
      onConfirm={() =>
        leave.mutate(wallet.id, {
          onSuccess: () => {
            toast.success("Đã rời ví.")
            onClose()
          },
        })
      }
      onClose={onClose}
    />
  )
}
