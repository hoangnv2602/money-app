"use client"

import { Lock, Mail, WalletMinimal } from "lucide-react"
import { useRouter } from "next/navigation"
import { useEffect, useState } from "react"
import { ApiError } from "@/shared/lib/http"
import { useAuthStatus } from "@/shared/lib/session"
import type { LoginDevice } from "@/shared/lib/types"
import { Button } from "@/shared/ui/button"
import { Field, IconInput } from "@/shared/ui/field"
import { useLogin } from "./auth.api"

const lastSeen = (days: number) => (days <= 0 ? "Dùng hôm nay" : `Dùng ${days} ngày trước`)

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
    <main className="grid min-h-dvh place-items-center p-4">
      <div className="w-full max-w-sm">
        <WalletMinimal aria-hidden className="mx-auto mb-6 size-16 text-primary" />
        <h1 className="text-center text-2xl font-bold">{blocked ? "Đã đủ số thiết bị" : "Chào mừng trở lại"}</h1>
        {!blocked && <p className="mt-1 text-center text-sm text-muted">Đăng nhập để quản lý tài chính</p>}

        {blocked ? (
          <div className="mt-2 flex flex-col gap-4">
            <p className="text-center text-sm text-muted">
              Gói của bạn cho phép {blocked.maxDevices} thiết bị. Chọn một thiết bị để đăng xuất rồi vào bằng trình duyệt này.
            </p>
            <ul className="flex flex-col gap-2">
              {devices.map((device) => (
                <li key={device.id} className="flex items-center gap-3 rounded-xl bg-card p-3 text-sm shadow-card">
                  <span className="min-w-0 flex-1">
                    <span className="block truncate font-medium">{device.deviceName || "Thiết bị không rõ tên"}</span>
                    <span className="text-xs text-muted">{lastSeen(device.daysSinceLastSeen)}</span>
                  </span>
                  <Button
                    variant="outline"
                    disabled={login.isPending}
                    onClick={() => login.mutate({ email: email.trim(), password, revokeDeviceId: device.id })}
                  >
                    Đăng xuất
                  </Button>
                </li>
              ))}
            </ul>
            <Button variant="ghost" onClick={() => login.reset()}>
              Quay lại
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
            <Field label="Mật khẩu">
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
              {login.isPending ? "Đang đăng nhập…" : "Đăng nhập"}
            </Button>
            <p className="text-center text-xs text-muted">Chưa có tài khoản hoặc quên mật khẩu? Hãy dùng app điện thoại.</p>
          </form>
        )}
      </div>
    </main>
  )
}
