"use client"

import { ScanLine } from "lucide-react"
import { useRef } from "react"
import { toast } from "sonner"
import { errorMessage } from "@/shared/lib/http"
import { t } from "@/shared/lib/i18n"
import { resizePhoto } from "@/shared/lib/resizePhoto"
import { Button } from "@/shared/ui/button"
import { useAiGate } from "./AiGate"
import { useAssistantStatus, useReadReceipt, type Receipt } from "./assistant.api"

/** Chọn ảnh hoá đơn, đọc rồi đưa lại kết quả kèm chính tấm ảnh. Máy chủ chưa bật AI thì không hiện gì. */
export function ReceiptReader({ onRead }: { onRead: (receipt: Receipt, photo: Blob) => void }) {
  const { data: status } = useAssistantStatus()
  const input = useRef<HTMLInputElement>(null)
  const read = useReadReceipt()
  const { run, gate } = useAiGate()

  if (!status?.isAvailable) return null

  const scan = async (file: File) => {
    let photo: Blob
    try {
      photo = await resizePhoto(file)
    } catch {
      toast.error(t("Không mở được ảnh này. Hãy chọn ảnh JPG, PNG hoặc WebP.", "Couldn't open this photo. Please choose a JPG, PNG or WebP."))
      return
    }
    try {
      onRead(await read.mutateAsync(photo), photo)
    } catch (error) {
      toast.error(errorMessage(error))
    }
  }

  return (
    <>
      <Button variant="outline" className="self-start" disabled={read.isPending} onClick={() => run(() => input.current?.click())}>
        <ScanLine /> {read.isPending ? t("Đang đọc hoá đơn…", "Reading the receipt…") : t("Quét hoá đơn", "Scan receipt")}
      </Button>
      <input
        ref={input}
        type="file"
        accept="image/*"
        aria-label={t("Chọn ảnh hoá đơn", "Choose a receipt photo")}
        className="hidden"
        onChange={(event) => {
          const [file] = event.target.files ?? []
          event.target.value = ""
          if (file) void scan(file)
        }}
      />
      {gate}
    </>
  )
}
