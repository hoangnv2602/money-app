"use client"

import { Mail } from "lucide-react"
import Link from "next/link"
import { useState } from "react"
import { Button } from "@/shared/ui/button"
import { Field, IconInput } from "@/shared/ui/field"
import { AuthCard, authLink, FormError } from "./AuthCard"
import { useForgotPassword } from "./auth.api"

export function ForgotPasswordPage() {
  const forgot = useForgotPassword()
  const [email, setEmail] = useState("")
  const back = (
    <Link href="/login" className={`text-center text-sm ${authLink}`}>
      Quay lại đăng nhập
    </Link>
  )

  if (forgot.isSuccess) {
    return (
      <AuthCard title="Kiểm tra hộp thư">
        <div className="mt-4 flex flex-col gap-6">
          {/* Không nói email có tồn tại hay không, kẻo thành công cụ dò xem ai đã đăng ký. */}
          <p className="text-center text-sm text-muted">
            Nếu {email.trim()} có tài khoản, bạn sẽ nhận được liên kết đặt lại mật khẩu. Không thấy thì xem cả mục thư rác.
          </p>
          {back}
        </div>
      </AuthCard>
    )
  }

  return (
    <AuthCard title="Quên mật khẩu" subtitle="Nhập email để nhận liên kết đặt lại mật khẩu">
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
          {forgot.isPending ? "Đang gửi…" : "Gửi liên kết"}
        </Button>
        {back}
      </form>
    </AuthCard>
  )
}
