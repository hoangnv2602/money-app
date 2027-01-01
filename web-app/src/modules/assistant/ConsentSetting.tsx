"use client"

import { useState } from "react"
import { ConfirmDialog } from "@/shared/components/ConfirmDialog"
import { Card, Section } from "@/shared/components/states"
import { t } from "@/shared/lib/i18n"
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
    <Section title={t("Trợ lý AI", "AI assistant")}>
      <Card className="flex flex-wrap items-center gap-3">
        <span className="min-w-0 flex-1 text-sm">
          <span className="block font-medium">{t("Gửi dữ liệu cho AI", "Send data to AI")}</span>
          <span className="block text-xs text-muted">
            {status.hasConsented ? t("Đang cho phép, để quét hoá đơn và hỏi trợ lý.", "Allowed, for scanning receipts and asking the assistant.") : t("Chưa cho phép.", "Not allowed.")}
          </span>
        </span>
        <Button variant="outline" onClick={() => (status.hasConsented ? setRevoking(true) : run(() => {}))}>
          {status.hasConsented ? t("Tắt", "Turn off") : t("Bật", "Turn on")}
        </Button>
      </Card>
      {gate}
      {revoking && (
        <ConfirmDialog
          title={t("Ngừng gửi dữ liệu cho AI", "Stop sending data to AI")}
          message={t("Bạn không quét hoá đơn và hỏi trợ lý được nữa, tới khi đồng ý lại. Giao dịch trong sổ không đổi.", "You won't be able to scan receipts or ask the assistant until you agree again. Your transactions don't change.")}
          action={t("Tắt", "Turn off")}
          pending={consent.isPending}
          error={consent.error}
          onConfirm={() => consent.mutate(false, { onSuccess: () => setRevoking(false) })}
          onClose={() => setRevoking(false)}
        />
      )}
    </Section>
  )
}
