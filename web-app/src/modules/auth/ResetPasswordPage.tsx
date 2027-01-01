"use client"

import { Lock } from "lucide-react"
import Link from "next/link"
import { useSearchParams } from "next/navigation"
import { useState } from "react"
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
      <AuthCard title="Liên kết không đúng" subtitle="Hãy mở lại liên kết trong email, hoặc xin liên kết mới.">
        <p className="mt-6 text-center text-sm">
          <Link href="/forgot-password" className={authLink}>
            Gửi liên kết mới
          </Link>
        </p>
      </AuthCard>
    )
  }

  if (reset.isSuccess) {
    return (
      <AuthCard title="Đã đổi mật khẩu" subtitle="Mọi thiết bị đang đăng nhập đã bị đăng xuất.">
        <p className="mt-6 text-center text-sm">
          <Link href="/login" className={authLink}>
            Đăng nhập bằng mật khẩu mới
          </Link>
        </p>
      </AuthCard>
    )
  }

  return (
    <AuthCard title="Đặt mật khẩu mới">
      <form
        className="mt-6 flex flex-col gap-4"
        onSubmit={(event) => {
          event.preventDefault()
          const problem =
            password.length < MIN_PASSWORD
              ? `Mật khẩu phải có ít nhất ${MIN_PASSWORD} ký tự.`
              : password !== repeat
                ? "Hai lần nhập mật khẩu không giống nhau."
                : undefined
          setInvalid(problem)
          // Phiên đang mở ở trình duyệt này cũng vừa bị server huỷ.
          if (!problem) reset.mutate({ token, newPassword: password }, { onSuccess: endSession })
        }}
      >
        <Field label="Mật khẩu mới" error={invalid}>
          {(props) => (
            <IconInput icon={<Lock />} {...props} type="password" autoComplete="new-password" required autoFocus value={password} onChange={(event) => setPassword(event.target.value)} />
          )}
        </Field>
        <Field label="Nhập lại mật khẩu mới">
          {(props) => (
            <IconInput icon={<Lock />} {...props} type="password" autoComplete="new-password" required value={repeat} onChange={(event) => setRepeat(event.target.value)} />
          )}
        </Field>
        <FormError error={reset.error} />
        <Button type="submit" className="h-11" disabled={reset.isPending}>
          {reset.isPending ? "Đang lưu…" : "Đổi mật khẩu"}
        </Button>
      </form>
    </AuthCard>
  )
}
