"use client"

import { Lock } from "lucide-react"
import Link from "next/link"
import { useSearchParams } from "next/navigation"
import { useState } from "react"
import { en, t } from "@/shared/lib/i18n"
import { Button } from "@/shared/ui/button"
import { Field, IconInput } from "@/shared/ui/field"
import { AuthCard, authLink, FormError, MIN_PASSWORD } from "./AuthCard"
import { useEndSession, useResetPassword } from "./auth.api"

export function ResetPasswordPage() {
  const token = useSearchParams().get("token")
  const reset = useResetPassword()
  const endSession = useEndSession()
  const [password, setPassword] = useState("")
  const [repeat, setRepeat] = useState("")
  const [invalid, setInvalid] = useState<string>()

  if (!token) {
    return (
      <AuthCard title={t("Liên kết không đúng", "This link isn't right")} subtitle={t("Hãy mở lại liên kết trong email, hoặc xin liên kết mới.", "Open the link in the email again, or request a new one.")}>
        <p className="mt-6 text-center text-sm">
          <Link href="/forgot-password" className={authLink}>
            {t("Gửi liên kết mới", "Send a new link")}
          </Link>
        </p>
      </AuthCard>
    )
  }

  if (reset.isSuccess) {
    return (
      <AuthCard title={t("Đã đổi mật khẩu", "Password changed")} subtitle={t("Mọi thiết bị đang đăng nhập đã bị đăng xuất.", "All logged-in devices have been logged out.")}>
        <p className="mt-6 text-center text-sm">
          <Link href="/login" className={authLink}>
            {t("Đăng nhập bằng mật khẩu mới", "Log in with your new password")}
          </Link>
        </p>
      </AuthCard>
    )
  }

  return (
    <AuthCard title={t("Đặt mật khẩu mới", "Set a new password")}>
      <form
        className="mt-6 flex flex-col gap-4"
        onSubmit={(event) => {
          event.preventDefault()
          const problem =
            password.length < MIN_PASSWORD
              ? t(`Mật khẩu phải có ít nhất ${MIN_PASSWORD} ký tự.`, en`Password must be at least ${MIN_PASSWORD} characters.`)
              : password !== repeat
                ? t("Hai lần nhập mật khẩu không giống nhau.", "The two passwords don't match.")
                : undefined
          setInvalid(problem)
          // Phiên đang mở ở trình duyệt này cũng vừa bị server huỷ.
          if (!problem) reset.mutate({ token, newPassword: password }, { onSuccess: endSession })
        }}
      >
        <Field label={t("Mật khẩu mới", "New password")} error={invalid}>
          {(props) => (
            <IconInput icon={<Lock />} {...props} type="password" autoComplete="new-password" required autoFocus value={password} onChange={(event) => setPassword(event.target.value)} />
          )}
        </Field>
        <Field label={t("Nhập lại mật khẩu mới", "Repeat new password")}>
          {(props) => (
            <IconInput icon={<Lock />} {...props} type="password" autoComplete="new-password" required value={repeat} onChange={(event) => setRepeat(event.target.value)} />
          )}
        </Field>
        <FormError error={reset.error} />
        <Button type="submit" className="h-11" disabled={reset.isPending}>
          {reset.isPending ? t("Đang lưu…", "Saving…") : t("Đổi mật khẩu", "Change password")}
        </Button>
      </form>
    </AuthCard>
  )
}
