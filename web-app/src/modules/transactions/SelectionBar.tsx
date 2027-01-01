"use client"

import { Trash2 } from "lucide-react"
import { useState } from "react"
import { toast } from "sonner"
import { ConfirmDialog } from "@/shared/components/ConfirmDialog"
import { Button } from "@/shared/ui/button"
import { useDeleteTransactions } from "./transactions.api"

export function SelectionBar({ ids, onDone }: { ids: string[]; onDone: () => void }) {
  const [asking, setAsking] = useState(false)
  const remove = useDeleteTransactions()

  // Chờ bằng promise chứ không dùng onSuccess của mutate: xoá hết tháng thì thanh này biến mất trước khi nó kịp chạy.
  const confirm = async () => {
    const failed = await remove.mutateAsync(ids)
    if (failed > 0) toast.error(`Còn ${failed} giao dịch chưa xoá được. Hãy thử lại.`)
    else toast.success("Đã xoá các giao dịch đã chọn.")
    onDone()
  }

  return (
    <div className="sticky top-2 z-20 mb-4 flex flex-wrap items-center gap-2 rounded-2xl border bg-card p-3 text-sm shadow-card">
      <span aria-live="polite" className="flex-1 px-1 font-medium">
        {ids.length === 0 ? "Bấm vào giao dịch để chọn" : `Đã chọn ${ids.length}`}
      </span>
      <Button variant="danger" disabled={ids.length === 0} onClick={() => setAsking(true)}>
        <Trash2 /> Xoá
      </Button>
      <Button variant="outline" onClick={onDone}>
        Xong
      </Button>
      {asking && (
        <ConfirmDialog
          title="Xoá giao dịch"
          message={`Xoá ${ids.length} giao dịch đã chọn? Khoản chuyển tiền sẽ mất cả hai vế. Số dư ví sẽ tính lại.`}
          action="Xoá"
          danger
          pending={remove.isPending}
          error={remove.error}
          onConfirm={() => void confirm()}
          onClose={() => setAsking(false)}
        />
      )}
    </div>
  )
}
