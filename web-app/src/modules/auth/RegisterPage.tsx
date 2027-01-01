"use client"

import { KeyRound, Lock, Mail, User } from "lucide-react"
import Link from "next/link"
import { useRouter } from "next/navigation"
import { useEffect, useState } from "react"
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
      <AuthCard title="Nhập mã xác minh" subtitle={`Mã 6 số đã gửi tới ${email}`}>
        <form
          className="mt-6 flex flex-col gap-4"
          onSubmit={(event) => {
            event.preventDefault()
            register.mutate({ email, code: form.code.trim(), password: form.password, fullName: form.fullName.trim() })
          }}
        >
          <Field label="Mã xác minh">
            {(props) => <IconInput icon={<KeyRound />} {...props} {...field("code")} inputMode="numeric" autoComplete="one-time-code" maxLength={6} autoFocus />}
          </Field>
          <FormError error={register.error ?? sendCode.error} />
          <Button type="submit" className="h-11" disabled={register.isPending || form.code.trim().length !== 6}>
            {register.isPending ? "Đang tạo tài khoản…" : "Tạo tài khoản"}
          </Button>
          <div className="flex flex-wrap justify-between gap-2">
            <Button variant="ghost" onClick={() => setWaiting(false)}>
              Sửa thông tin
            </Button>
            <Button variant="ghost" disabled={left > 0 || sendCode.isPending} onClick={send}>
              {left > 0 ? `Gửi lại mã sau ${left} giây` : "Gửi lại mã"}
            </Button>
          </div>
        </form>
      </AuthCard>
    )
  }

  return (
    <AuthCard title="Tạo tài khoản" subtitle="Dùng chung cho cả web và app điện thoại">
      <form
        className="mt-6 flex flex-col gap-4"
        onSubmit={(event) => {
          event.preventDefault()
          const problems = {
            password: form.password.length < MIN_PASSWORD ? `Mật khẩu phải có ít nhất ${MIN_PASSWORD} ký tự.` : undefined,
            repeat: form.repeat !== form.password ? "Hai lần nhập mật khẩu không giống nhau." : undefined,
          }
          setInvalid(problems)
          if (!problems.password && !problems.repeat) send()
        }}
      >
        <Field label="Họ tên">{(props) => <IconInput icon={<User />} {...props} {...field("fullName")} autoComplete="name" maxLength={100} autoFocus />}</Field>
        <Field label="Email">{(props) => <IconInput icon={<Mail />} {...props} {...field("email")} type="email" autoComplete="username" />}</Field>
        <Field label="Mật khẩu" error={invalid.password}>
          {(props) => <IconInput icon={<Lock />} {...props} {...field("password")} type="password" autoComplete="new-password" />}
        </Field>
        <Field label="Nhập lại mật khẩu" error={invalid.repeat}>
          {(props) => <IconInput icon={<Lock />} {...props} {...field("repeat")} type="password" autoComplete="new-password" />}
        </Field>
        <FormError error={sendCode.error} />
        <Button type="submit" className="h-11" disabled={sendCode.isPending}>
          {sendCode.isPending ? "Đang gửi mã…" : "Tiếp tục"}
        </Button>
        <p className="text-center text-sm text-muted">
          Đã có tài khoản?{" "}
          <Link href="/login" className={authLink}>
            Đăng nhập
          </Link>
        </p>
      </form>
    </AuthCard>
  )
}
