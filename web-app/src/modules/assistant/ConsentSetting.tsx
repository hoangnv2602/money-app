"use client"

import { useState } from "react"
import { ConfirmDialog } from "@/shared/components/ConfirmDialog"
import { Card, Section } from "@/shared/components/states"
import { Button } from "@/shared/ui/button"
import { useAiGate } from "./AiGate"
import { useAssistantStatus, useSetConsent } from "./assistant.api"

/** Chỗ rút lại lời đồng ý. Máy chủ chưa bật AI thì không hiện. */
export function ConsentSetting() {
  const { data: status } = useAssistantStatus()
  const consent = useSetConsent()
  const [revoking, setRevoking] = useState(false)
  const { run, gate } = useAiGate()

  if (!status?.isAvailable) return null
  return (
    <Section title="Trợ lý AI">
      <Card className="flex flex-wrap items-center gap-3">
        <span className="min-w-0 flex-1 text-sm">
          <span className="block font-medium">Gửi dữ liệu cho AI</span>
          <span className="block text-xs text-muted">
            {status.hasConsented ? "Đang cho phép, để quét hoá đơn và hỏi trợ lý." : "Chưa cho phép."}
          </span>
        </span>
        <Button variant="outline" onClick={() => (status.hasConsented ? setRevoking(true) : run(() => {}))}>
          {status.hasConsented ? "Tắt" : "Bật"}
        </Button>
      </Card>
      {gate}
      {revoking && (
        <ConfirmDialog
          title="Ngừng gửi dữ liệu cho AI"
          message="Bạn không quét hoá đơn và hỏi trợ lý được nữa, tới khi đồng ý lại. Giao dịch trong sổ không đổi."
          action="Tắt"
          pending={consent.isPending}
          error={consent.error}
          onConfirm={() => consent.mutate(false, { onSuccess: () => setRevoking(false) })}
          onClose={() => setRevoking(false)}
        />
      )}
    </Section>
  )
}
