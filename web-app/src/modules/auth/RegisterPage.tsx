"use client"

import { KeyRound, Lock, Mail, User } from "lucide-react"
import Link from "next/link"
import { useRouter } from "next/navigation"
import { useEffect, useState } from "react"
import { LegalLinks } from "@/shared/components/LegalLinks"
import { en, t } from "@/shared/lib/i18n"
import { useAuthStatus } from "@/shared/lib/session"
import { Button } from "@/shared/ui/button"
import { Field, IconInput } from "@/shared/ui/field"
import { AuthCard, authLink, FormError, MIN_PASSWORD } from "./AuthCard"
import { useRegister, useSendRegistrationCode } from "./auth.api"
import { useCountdown } from "./useCountdown"

/** Hai bước như app: gửi mã tới email trước, đúng mã mới tạo tài khoản. */
export function RegisterPage() {
  const router = useRouter()
  const status = useAuthStatus()
  const sendCode = useSendRegistrationCode()
  const register = useRegister()
  const [form, setForm] = useState({ fullName: "", email: "", password: "", repeat: "", code: "" })
  const [waiting, setWaiting] = useState(false)
  const [invalid, setInvalid] = useState<{ password?: string; repeat?: string }>({})
  const [left, startCountdown] = useCountdown()

  useEffect(() => {
    if (status === "authed") router.replace("/overview")
  }, [status, router])

  const email = form.email.trim()
  const field = (name: keyof typeof form) => ({
    required: true,
    value: form[name],
    onChange: (event: { target: { value: string } }) => setForm({ ...form, [name]: event.target.value }),
  })
  const send = () =>
    sendCode.mutate(email, {
      onSuccess: ({ resendAfterSeconds }) => {
        setWaiting(true)
        startCountdown(resendAfterSeconds)
      },
    })

  if (waiting) {
    return (
      <AuthCard title={t("Nhập mã xác minh", "Enter the verification code")} subtitle={t(`Mã 6 số đã gửi tới ${email}`, en`We sent a 6-digit code to ${email}`)}>
        <form
          className="mt-6 flex flex-col gap-4"
          onSubmit={(event) => {
            event.preventDefault()
            register.mutate({ email, code: form.code.trim(), password: form.password, fullName: form.fullName.trim() })
          }}
        >
          <Field label={t("Mã xác minh", "Verification code")}>
            {(props) => <IconInput icon={<KeyRound />} {...props} {...field("code")} inputMode="numeric" autoComplete="one-time-code" maxLength={6} autoFocus />}
          </Field>
          <FormError error={register.error ?? sendCode.error} />
          <Button type="submit" className="h-11" disabled={register.isPending || form.code.trim().length !== 6}>
            {register.isPending ? t("Đang tạo tài khoản…", "Creating account…") : t("Tạo tài khoản", "Create account")}
          </Button>
          <div className="flex flex-wrap justify-between gap-2">
            <Button variant="ghost" onClick={() => setWaiting(false)}>
              {t("Sửa thông tin", "Edit details")}
            </Button>
            <Button variant="ghost" disabled={left > 0 || sendCode.isPending} onClick={send}>
              {left > 0 ? t(`Gửi lại mã sau ${left} giây`, en`Resend code in ${left} seconds`) : t("Gửi lại mã", "Resend code")}
            </Button>
          </div>
        </form>
      </AuthCard>
    )
  }

  return (
    <AuthCard title={t("Tạo tài khoản", "Create account")} subtitle={t("Dùng chung cho cả web và app điện thoại", "Works on both the web and the mobile app")}>
      <form
        className="mt-6 flex flex-col gap-4"
        onSubmit={(event) => {
          event.preventDefault()
          const problems = {
            password: form.password.length < MIN_PASSWORD ? t(`Mật khẩu phải có ít nhất ${MIN_PASSWORD} ký tự.`, en`Password must be at least ${MIN_PASSWORD} characters.`) : undefined,
            repeat: form.repeat !== form.password ? t("Hai lần nhập mật khẩu không giống nhau.", "The two passwords don't match.") : undefined,
          }
          setInvalid(problems)
          if (!problems.password && !problems.repeat) send()
        }}
      >
        <Field label={t("Họ tên", "Full name")}>{(props) => <IconInput icon={<User />} {...props} {...field("fullName")} autoComplete="name" maxLength={100} autoFocus />}</Field>
        <Field label="Email">{(props) => <IconInput icon={<Mail />} {...props} {...field("email")} type="email" autoComplete="username" />}</Field>
        <Field label={t("Mật khẩu", "Password")} error={invalid.password}>
          {(props) => <IconInput icon={<Lock />} {...props} {...field("password")} type="password" autoComplete="new-password" />}
        </Field>
        <Field label={t("Nhập lại mật khẩu", "Repeat password")} error={invalid.repeat}>
          {(props) => <IconInput icon={<Lock />} {...props} {...field("repeat")} type="password" autoComplete="new-password" />}
        </Field>
        <FormError error={sendCode.error} />
        <Button type="submit" className="h-11" disabled={sendCode.isPending}>
          {sendCode.isPending ? t("Đang gửi mã…", "Sending code…") : t("Tiếp tục", "Continue")}
        </Button>
        <div className="text-center text-xs text-muted">
          {t("Tạo tài khoản là bạn đồng ý với Điều khoản sử dụng và Chính sách bảo mật.", "By creating an account, you agree to the Terms of use and the Privacy policy.")}
          <LegalLinks className="mt-1 justify-center" />
        </div>
        <p className="text-center text-sm text-muted">
          {t("Đã có tài khoản?", "Already have an account?")}{" "}
          <Link href="/login" className={authLink}>
            {t("Đăng nhập", "Log in")}
          </Link>
        </p>
      </form>
    </AuthCard>
  )
}
