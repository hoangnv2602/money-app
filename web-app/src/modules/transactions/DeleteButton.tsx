"use client"

import { Trash2 } from "lucide-react"
import { useState } from "react"
import { toast } from "sonner"
import { errorMessage } from "@/shared/lib/http"
import { Button } from "@/shared/ui/button"
import { useDeleteTransaction, type Transaction } from "./transactions.api"

/** Hỏi lại ngay tại chỗ nút Xoá, và nói rõ chuyện gì sẽ đổi theo. */
export function DeleteButton({ tx, onDone }: { tx: Transaction; onDone: () => void }) {
  const [asking, setAsking] = useState(false)
  const remove = useDeleteTransaction()

  if (!asking) {
    return (
      <Button variant="danger" onClick={() => setAsking(true)}>
        <Trash2 /> Xoá
      </Button>
    )
  }

  return (
    <div role="alert" className="flex flex-1 flex-wrap items-center gap-2 text-sm">
      <span className="min-w-40 flex-1">
        {tx.isTransfer ? "Xoá cả hai vế của lần chuyển tiền này?" : "Xoá giao dịch này?"} Số dư ví sẽ tính lại.
      </span>
      <Button variant="outline" onClick={() => setAsking(false)}>
        Giữ lại
      </Button>
      <Button
        variant="danger"
        disabled={remove.isPending}
        onClick={() =>
          remove.mutate(tx.id, {
            onSuccess: () => {
              toast.success("Đã xoá giao dịch.")
              onDone()
            },
            onError: (error) => toast.error(errorMessage(error)),
          })
        }
      >
        Xoá
      </Button>
    </div>
  )
}
