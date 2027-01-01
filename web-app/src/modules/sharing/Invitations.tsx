"use client"

import { Mail } from "lucide-react"
import Link from "next/link"
import { toast } from "sonner"
import { errorMessage } from "@/shared/lib/http"
import { en, t } from "@/shared/lib/i18n"
import { Button } from "@/shared/ui/button"
import { permissionLabel, useAcceptInvitation, useDeleteShare, useInvitations } from "./sharing.api"

/** Lời mời đang chờ mình trả lời; không có thì không chiếm chỗ. */
export function Invitations() {
  const { data } = useInvitations()
  const accept = useAcceptInvitation()
  const decline = useDeleteShare()
  const busy = accept.isPending || decline.isPending
  const onError = (error: Error) => toast.error(errorMessage(error))

  if (data === null) {
    return (
      <p className="rounded-2xl bg-primary/10 p-4 text-sm">
        {t("Email của bạn chưa xác minh nên chưa nhận được lời mời dùng chung ví.", "Your email isn't verified, so you can't receive wallet invitations yet.")}{" "}
        <Link href="/settings/account" className="font-medium text-primary hover:underline">
          {t("Xác minh email", "Verify email")}
        </Link>
      </p>
    )
  }

  return data?.map((invitation) => (
    <section key={invitation.id} className="flex flex-wrap items-center gap-3 rounded-2xl bg-primary/10 p-4">
      <Mail aria-hidden className="size-5 shrink-0 text-primary" />
      <div className="min-w-48 flex-1">
        <p className="text-sm font-bold">{t(`Lời mời dùng chung ví ${invitation.walletName}`, en`Invitation to share the wallet ${invitation.walletName}`)}</p>
        <p className="text-xs text-muted">{t(`${invitation.ownerName} (${invitation.ownerEmail}) mời bạn, quyền: ${permissionLabel(invitation.permission)?.toLowerCase()}`, en`${invitation.ownerName} (${invitation.ownerEmail}) invited you. Permission: ${permissionLabel(invitation.permission)?.toLowerCase()}`)}</p>
      </div>
      <div className="flex gap-2">
        <Button variant="outline" disabled={busy} onClick={() => decline.mutate(invitation.id, { onError })}>
          {t("Từ chối", "Decline")}
        </Button>
        <Button disabled={busy} onClick={() => accept.mutate(invitation.id, { onSuccess: () => toast.success(t("Đã thêm ví vào danh sách.", "The wallet was added to your list.")), onError })}>
          {t("Đồng ý", "Agree")}
        </Button>
      </div>
    </section>
  ))
}
