"use client"

import { useMutation } from "@tanstack/react-query"
import { useState } from "react"
import { toast } from "sonner"
import { Card, Section } from "@/shared/components/states"
import { errorMessage } from "@/shared/lib/http"
import { t } from "@/shared/lib/i18n"
import { useSessionUser } from "@/shared/lib/session"
import { Button } from "@/shared/ui/button"
import { pushConfigured, pushOwner, pushSupported, registerPush, unregisterPush } from "./push"

export function PushSetting() {
  const userId = useSessionUser()?.id
  const owner = pushOwner.use()
  const supported = pushSupported()
  const [permission, setPermission] = useState(() => (supported ? Notification.permission : "denied"))
  const enabled = permission === "granted" && !!userId && owner === userId

  const toggle = useMutation({
    mutationFn: async () => {
      if (enabled) {
        await unregisterPush()
        pushOwner.set(null)
        return
      }
      const answer = await Notification.requestPermission()
      setPermission(answer)
      if (answer !== "granted" || !userId) return
      await registerPush()
      pushOwner.set(userId)
    },
    onError: (error) => {
      console.error("Không đổi được cài đặt thông báo", error)
      toast.error(errorMessage(error))
    },
  })

  if (!pushConfigured) return null
  return (
    <Section title={t("Thông báo", "Notifications")}>
      <Card className="flex flex-wrap items-center gap-3">
        <p className="min-w-0 flex-1 text-sm">
          {!supported
            ? t("Trình duyệt này không nhận được thông báo.", "This browser doesn't support notifications.")
            : permission === "denied"
              ? t("Trình duyệt đang chặn thông báo của trang này. Hãy cho phép trong cài đặt của trình duyệt rồi tải lại trang.", "Notifications are blocked for this site. Allow them in your browser settings, then reload the page.")
              : t("Nhận nhắc nhở, hoá đơn tới hạn, cảnh báo ngân sách và thay đổi ở ví dùng chung trên trình duyệt này.", "Get reminders, due bills, budget alerts and shared wallet updates in this browser.")}
        </p>
        {supported && permission !== "denied" && (
          <Button variant="outline" disabled={toggle.isPending} onClick={() => toggle.mutate()}>
            {enabled ? t("Tắt", "Turn off") : t("Bật", "Turn on")}
          </Button>
        )}
      </Card>
    </Section>
  )
}
