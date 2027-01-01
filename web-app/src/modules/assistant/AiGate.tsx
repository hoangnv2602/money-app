"use client"

import Link from "next/link"
import { useState } from "react"
import { Button } from "@/shared/ui/button"
import { Dialog } from "@/shared/ui/dialog"
import { errorMessage } from "@/shared/lib/http"
import { useAssistantStatus, useSetConsent } from "./assistant.api"

/**
 * Chặn trước mọi lần gửi dữ liệu cho AI. Gọi `run(việc)`: gói đủ và đã đồng ý thì làm ngay, chưa thì hỏi;
 * đồng ý xong mới làm. Nhớ dựng `gate` trong trang.
 */
export function useAiGate() {
  const { data: status } = useAssistantStatus()
  const consent = useSetConsent()
  const [waiting, setWaiting] = useState<(() => void) | null>(null)

  const run = (action: () => void) => {
    if (status?.isPremium && status.hasConsented) action()
    else setWaiting(() => action)
  }
  const close = () => {
    consent.reset()
    setWaiting(null)
  }

  const gate = waiting && status && (
    <Dialog open onClose={close} title={status.isPremium ? "Gửi dữ liệu cho dịch vụ AI" : "Cần gói Premium"} className="sm:max-w-md">
      <div className="flex flex-col gap-3 overflow-y-auto p-5 text-sm">
        {status.isPremium ? (
          <>
            <p>
              Để dùng chức năng này, trang web gửi ảnh hoá đơn bạn quét, câu hỏi của bạn và những số liệu trong sổ liên quan tới câu hỏi
              (số tiền, danh mục, ghi chú, tên ví, tên người vay nợ) tới dịch vụ AI Claude của công ty Anthropic ở Mỹ.
            </p>
            <p>Máy chủ của chúng tôi không lưu cuộc trò chuyện. Anthropic có thể giữ dữ liệu tới 30 ngày.</p>
            <p>Bạn tắt được bất cứ lúc nào ở Cài đặt.</p>
          </>
        ) : (
          <p>Quét hoá đơn và trợ lý AI cần gói Premium.</p>
        )}
        {consent.error && (
          <p role="alert" className="text-expense">
            {errorMessage(consent.error)}
          </p>
        )}
      </div>
      <footer className="flex justify-end gap-2 border-t p-4">
        <Button variant="outline" onClick={close}>
          Để sau
        </Button>
        {status.isPremium ? (
          <Button
            disabled={consent.isPending}
            onClick={() =>
              consent.mutate(true, {
                onSuccess: () => {
                  setWaiting(null)
                  waiting()
                },
              })
            }
          >
            Đồng ý
          </Button>
        ) : (
          <Link href="/premium" className="inline-flex h-10 items-center rounded-xl bg-primary px-4 text-sm font-medium text-white hover:brightness-110">
            Xem các gói
          </Link>
        )}
      </footer>
    </Dialog>
  )

  return { run, gate }
}
