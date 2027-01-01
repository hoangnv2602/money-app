"use client"

import { Lock, Mail } from "lucide-react"
import Link from "next/link"
import { useRouter } from "next/navigation"
import { useEffect, useState } from "react"
import { ApiError } from "@/shared/lib/http"
import { en, t } from "@/shared/lib/i18n"
import { useAuthStatus } from "@/shared/lib/session"
import type { LoginDevice } from "@/shared/lib/types"
import { Button } from "@/shared/ui/button"
import { Field, IconInput } from "@/shared/ui/field"
import { AuthCard, authLink, lastSeen } from "./AuthCard"
import { useLogin } from "./auth.api"

export function LoginPage() {
  const router = useRouter()
  const status = useAuthStatus()
  const login = useLogin()
  const [email, setEmail] = useState("")
  const [password, setPassword] = useState("")

  useEffect(() => {
    if (status === "authed") router.replace("/overview")
  }, [status, router])

  const blocked = login.error instanceof ApiError && login.error.body?.code === "DEVICE_LIMIT_REACHED" ? login.error.body : null
  const devices: LoginDevice[] = blocked?.devices ?? []

  return (
    <AuthCard title={blocked ? t("Đã đủ số thiết bị", "Device limit reached") : t("Chào mừng trở lại", "Welcome back")} subtitle={blocked ? undefined : t("Đăng nhập để quản lý tài chính", "Log in to manage your money")}>

        {blocked ? (
          <div className="mt-2 flex flex-col gap-4">
            <p className="text-center text-sm text-muted">{t(`Gói của bạn cho phép ${blocked.maxDevices} thiết bị. Chọn một thiết bị để đăng xuất rồi vào bằng trình duyệt này.`, en`Your plan allows ${blocked.maxDevices} devices. Choose one to log out, then continue in this browser.`)}</p>
            <ul className="flex flex-col gap-2">
              {devices.map((device) => (
                <li key={device.id} className="flex items-center gap-3 rounded-xl bg-card p-3 text-sm shadow-card">
                  <span className="min-w-0 flex-1">
                    <span className="block truncate font-medium">{device.deviceName || t("Thiết bị không rõ tên", "Unnamed device")}</span>
                    <span className="text-xs text-muted">{lastSeen(device.daysSinceLastSeen)}</span>
                  </span>
                  <Button
                    variant="outline"
                    disabled={login.isPending}
                    onClick={() => login.mutate({ email: email.trim(), password, revokeDeviceId: device.id })}
                  >
                    {t("Đăng xuất", "Log out")}
                  </Button>
                </li>
              ))}
            </ul>
            <Button variant="ghost" onClick={() => login.reset()}>
              {t("Quay lại", "Back")}
            </Button>
          </div>
        ) : (
          <form
            className="mt-6 flex flex-col gap-4"
            onSubmit={(event) => {
              event.preventDefault()
              login.mutate({ email: email.trim(), password })
            }}
          >
            <Field label="Email">
              {(props) => (
                <IconInput icon={<Mail />} {...props} type="email" autoComplete="username" required autoFocus value={email} onChange={(e) => setEmail(e.target.value)} />
              )}
            </Field>
            <Field label={t("Mật khẩu", "Password")}>
              {(props) => (
                <IconInput icon={<Lock />} {...props} type="password" autoComplete="current-password" required value={password} onChange={(e) => setPassword(e.target.value)} />
              )}
            </Field>
            {login.error && (
              <p role="alert" className="text-sm text-expense">
                {login.error.message}
              </p>
            )}
            <Button type="submit" disabled={login.isPending} className="h-11">
              {login.isPending ? t("Đang đăng nhập…", "Logging in…") : t("Đăng nhập", "Log in")}
            </Button>
            <div className="flex flex-wrap justify-between gap-2 text-sm">
              <Link href="/forgot-password" className={authLink}>
                {t("Quên mật khẩu?", "Forgot password?")}
              </Link>
              <Link href="/register" className={authLink}>
                {t("Tạo tài khoản", "Create account")}
              </Link>
            </div>
          </form>
        )}
    </AuthCard>
  )
}
