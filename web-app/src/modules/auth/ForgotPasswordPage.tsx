"use client"

import { Mail } from "lucide-react"
import Link from "next/link"
import { useState } from "react"
import { en, t } from "@/shared/lib/i18n"
import { Button } from "@/shared/ui/button"
import { Field, IconInput } from "@/shared/ui/field"
import { AuthCard, authLink, FormError } from "./AuthCard"
import { useForgotPassword } from "./auth.api"

export function ForgotPasswordPage() {
  const forgot = useForgotPassword()
  const [email, setEmail] = useState("")
  const back = (
    <Link href="/login" className={`text-center text-sm ${authLink}`}>
      {t("Quay lại đăng nhập", "Back to log in")}
    </Link>
  )

  if (forgot.isSuccess) {
    return (
      <AuthCard title={t("Kiểm tra hộp thư", "Check your inbox")}>
        <div className="mt-4 flex flex-col gap-6">
          {/* Không nói email có tồn tại hay không, kẻo thành công cụ dò xem ai đã đăng ký. */}
          <p className="text-center text-sm text-muted">{t(`Nếu ${email.trim()} có tài khoản, bạn sẽ nhận được liên kết đặt lại mật khẩu. Không thấy thì xem cả mục thư rác.`, en`If ${email.trim()} has an account, you'll get a password reset link. If you don't see it, check your spam folder.`)}</p>
          {back}
        </div>
      </AuthCard>
    )
  }

  return (
    <AuthCard title={t("Quên mật khẩu", "Forgot password")} subtitle={t("Nhập email để nhận liên kết đặt lại mật khẩu", "Enter your email to get a password reset link")}>
      <form
        className="mt-6 flex flex-col gap-4"
        onSubmit={(event) => {
          event.preventDefault()
          forgot.mutate(email.trim())
        }}
      >
        <Field label="Email">
          {(props) => (
            <IconInput icon={<Mail />} {...props} type="email" autoComplete="username" required autoFocus value={email} onChange={(event) => setEmail(event.target.value)} />
          )}
        </Field>
        <FormError error={forgot.error} />
        <Button type="submit" className="h-11" disabled={forgot.isPending}>
          {forgot.isPending ? t("Đang gửi…", "Sending…") : t("Gửi liên kết", "Send link")}
        </Button>
        {back}
      </form>
    </AuthCard>
  )
}
