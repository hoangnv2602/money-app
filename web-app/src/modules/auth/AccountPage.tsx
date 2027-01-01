"use client"

import { ArrowLeft, MonitorSmartphone } from "lucide-react"
import Link from "next/link"
import { useState } from "react"
import { toast } from "sonner"
import { ConfirmDialog } from "@/shared/components/ConfirmDialog"
import { Toggle } from "@/shared/components/FormDialog"
import { PageHeader } from "@/shared/components/PageHeader"
import { Card, QueryView, Section } from "@/shared/components/states"
import { Button } from "@/shared/ui/button"
import { Field, Input } from "@/shared/ui/field"
import { FormError, lastSeen, MIN_PASSWORD } from "./AuthCard"
import {
  useChangePassword, useConfirmEmail, useDeleteAccount, useDevices, useEndSession, useProfile, useRevokeDevice, useSendEmailCode, useUpdateProfile,
  type Device, type Profile,
} from "./auth.api"
import { useCountdown } from "./useCountdown"

function ProfileForm({ profile }: { profile: Profile }) {
  const save = useUpdateProfile()
  const [fullName, setFullName] = useState(profile.fullName)
  const [phoneNumber, setPhoneNumber] = useState(profile.phoneNumber ?? "")
  const changed = fullName.trim() !== profile.fullName || phoneNumber.trim() !== (profile.phoneNumber ?? "")

  return (
    <form
      className="flex flex-col gap-4"
      onSubmit={(event) => {
        event.preventDefault()
        save.mutate({ fullName: fullName.trim(), phoneNumber: phoneNumber.trim() }, { onSuccess: () => toast.success("Đã lưu thay đổi.") })
      }}
    >
      <Field label="Họ tên">
        {(props) => <Input {...props} required maxLength={100} autoComplete="name" value={fullName} onChange={(event) => setFullName(event.target.value)} />}
      </Field>
      <Field label="Số điện thoại">
        {(props) => <Input {...props} type="tel" maxLength={20} autoComplete="tel" value={phoneNumber} onChange={(event) => setPhoneNumber(event.target.value)} />}
      </Field>
      <FormError error={save.error} />
      <Button type="submit" className="self-start" disabled={!changed || !fullName.trim() || save.isPending}>
        {save.isPending ? "Đang lưu…" : "Lưu"}
      </Button>
    </form>
  )
}

/** Chưa xác minh thì không mời ai và không nhận lời mời ví chung được. */
function EmailStatus({ profile }: { profile: Profile }) {
  const send = useSendEmailCode()
  const confirm = useConfirmEmail()
  const [code, setCode] = useState("")
  const [left, startCountdown] = useCountdown()

  return (
    <div className="flex flex-col gap-3 border-b pb-4">
      <div className="flex flex-wrap items-center justify-between gap-2 text-sm">
        <span className="min-w-0">
          <span className="block text-xs text-muted">Email</span>
          <span className="block truncate font-medium">{profile.email}</span>
        </span>
        <span className={profile.emailVerified ? "text-income" : "text-warning"}>{profile.emailVerified ? "Đã xác minh" : "Chưa xác minh"}</span>
      </div>
      {!profile.emailVerified && (
        <form
          className="flex flex-col gap-3"
          onSubmit={(event) => {
            event.preventDefault()
            confirm.mutate(code.trim(), { onSuccess: () => toast.success("Đã xác minh email.") })
          }}
        >
          <p className="text-xs text-muted">Cần xác minh để chia sẻ ví và nhận lời mời dùng chung ví.</p>
          {send.isSuccess && (
            <div className="flex gap-2">
              <Input
                aria-label="Mã xác minh"
                placeholder="Mã 6 số trong email"
                inputMode="numeric"
                autoComplete="one-time-code"
                maxLength={6}
                value={code}
                onChange={(event) => setCode(event.target.value)}
              />
              <Button type="submit" className="h-11" disabled={code.trim().length !== 6 || confirm.isPending}>
                Xác minh
              </Button>
            </div>
          )}
          <FormError error={confirm.error ?? send.error} />
          <Button
            variant="outline"
            className="self-start"
            disabled={left > 0 || send.isPending}
            onClick={() => send.mutate(undefined, { onSuccess: ({ resendAfterSeconds }) => startCountdown(resendAfterSeconds) })}
          >
            {left > 0 ? `Gửi lại mã sau ${left} giây` : send.isSuccess ? "Gửi lại mã" : "Gửi mã xác minh"}
          </Button>
        </form>
      )}
    </div>
  )
}

function PasswordForm() {
  const change = useChangePassword()
  const endSession = useEndSession()
  const [form, setForm] = useState({ current: "", next: "", repeat: "" })
  const [everywhere, setEverywhere] = useState(true)
  const [invalid, setInvalid] = useState<string>()
  const field = (name: keyof typeof form, autoComplete: string) => ({
    type: "password",
    required: true,
    autoComplete,
    value: form[name],
    onChange: (event: { target: { value: string } }) => setForm({ ...form, [name]: event.target.value }),
  })

  return (
    <form
      className="flex flex-col gap-4"
      onSubmit={(event) => {
        event.preventDefault()
        const problem =
          form.next.length < MIN_PASSWORD
            ? `Mật khẩu phải có ít nhất ${MIN_PASSWORD} ký tự.`
            : form.next !== form.repeat
              ? "Hai lần nhập mật khẩu không giống nhau."
              : undefined
        setInvalid(problem)
        if (problem) return
        change.mutate(
          { currentPassword: form.current, newPassword: form.next, logoutAllDevices: everywhere },
          {
            onSuccess: () => {
              toast.success(everywhere ? "Đã đổi mật khẩu. Hãy đăng nhập lại." : "Đã đổi mật khẩu.")
              // Server vừa huỷ mọi phiên, kể cả phiên này.
              if (everywhere) endSession()
              else setForm({ current: "", next: "", repeat: "" })
            },
          },
        )
      }}
    >
      <Field label="Mật khẩu hiện tại">{(props) => <Input {...props} {...field("current", "current-password")} />}</Field>
      <Field label="Mật khẩu mới" error={invalid}>
        {(props) => <Input {...props} {...field("next", "new-password")} />}
      </Field>
      <Field label="Nhập lại mật khẩu mới">{(props) => <Input {...props} {...field("repeat", "new-password")} />}</Field>
      <Toggle
        label="Đăng xuất mọi thiết bị"
        hint="Nên bật nếu bạn nghĩ người khác đã biết mật khẩu cũ."
        checked={everywhere}
        onChange={(event) => setEverywhere(event.target.checked)}
      />
      <FormError error={change.error} />
      <Button type="submit" className="self-start" disabled={change.isPending}>
        {change.isPending ? "Đang lưu…" : "Đổi mật khẩu"}
      </Button>
    </form>
  )
}

function RevokeDialog({ device, onClose }: { device: Device; onClose: () => void }) {
  const revoke = useRevokeDevice(device.id)
  return (
    <ConfirmDialog
      title="Đăng xuất thiết bị"
      message={`Đăng xuất ${device.deviceName || "thiết bị này"}? Giao dịch chưa kịp đồng bộ trên máy đó sẽ gửi lên khi đăng nhập lại.`}
      action="Đăng xuất"
      danger
      pending={revoke.isPending}
      error={revoke.error}
      onConfirm={() => revoke.mutate(undefined, { onSuccess: onClose })}
      onClose={onClose}
    />
  )
}

function DeleteAccount() {
  const remove = useDeleteAccount()
  const endSession = useEndSession()
  const [open, setOpen] = useState(false)
  const [password, setPassword] = useState("")
  const [sure, setSure] = useState(false)

  if (!open) {
    return (
      <Button variant="danger" className="self-start" onClick={() => setOpen(true)}>
        Xoá tài khoản
      </Button>
    )
  }
  return (
    <form
      className="flex flex-col gap-4"
      onSubmit={(event) => {
        event.preventDefault()
        remove.mutate(password, {
          onSuccess: () => {
            toast.success("Đã xoá tài khoản.")
            endSession()
          },
        })
      }}
    >
      <p className="text-sm">
        Toàn bộ ví, giao dịch, ngân sách và ảnh của bạn sẽ bị xoá vĩnh viễn, không lấy lại được. Người đang dùng chung ví của bạn cũng
        mất quyền xem. Nên xuất dữ liệu ra file trước.
      </p>
      <Field label="Mật khẩu">
        {(props) => <Input {...props} type="password" required autoComplete="current-password" value={password} onChange={(event) => setPassword(event.target.value)} />}
      </Field>
      <p className="text-xs text-muted">Tài khoản tạo bằng Google chưa có mật khẩu: hãy đặt một mật khẩu ở trang Quên mật khẩu trước.</p>
      <Toggle label="Tôi hiểu dữ liệu không lấy lại được" checked={sure} onChange={(event) => setSure(event.target.checked)} />
      <FormError error={remove.error} />
      <div className="flex gap-2">
        <Button variant="outline" onClick={() => setOpen(false)}>
          Giữ tài khoản
        </Button>
        <Button type="submit" variant="danger" disabled={!sure || !password || remove.isPending}>
          {remove.isPending ? "Đang xoá…" : "Xoá vĩnh viễn"}
        </Button>
      </div>
    </form>
  )
}

export function AccountPage() {
  const profile = useProfile()
  const devices = useDevices()
  const [revoking, setRevoking] = useState<Device | null>(null)

  return (
    <>
      <Link href="/settings" className="mb-3 inline-flex items-center gap-1.5 text-sm text-muted hover:text-foreground">
        <ArrowLeft className="size-4" /> Cài đặt
      </Link>
      <PageHeader title="Tài khoản" />
      <div className="grid items-start gap-6 lg:grid-cols-2">
        <div className="flex min-w-0 flex-col gap-6">
          <Section title="Hồ sơ">
            <Card className="flex flex-col gap-4">
              <QueryView query={profile}>
                {(data) => (
                  <>
                    <EmailStatus profile={data} />
                    <ProfileForm profile={data} />
                  </>
                )}
              </QueryView>
            </Card>
          </Section>
          <Section title="Thiết bị đang đăng nhập">
            <Card className="flex flex-col gap-3">
              <QueryView query={devices} rows={2}>
                {(data) => (
                  <>
                    <ul className="flex flex-col divide-y">
                      {data.devices.map((device) => (
                        <li key={device.id} className="flex items-center gap-3 py-2.5 text-sm">
                          <MonitorSmartphone aria-hidden className="size-5 shrink-0 text-muted" />
                          <span className="min-w-0 flex-1">
                            <span className="block truncate font-medium">{device.deviceName || "Thiết bị không rõ tên"}</span>
                            <span className="block text-xs text-muted">{device.isCurrentDevice ? "Trình duyệt này" : lastSeen(device.daysSinceLastSeen)}</span>
                          </span>
                          {!device.isCurrentDevice && (
                            <Button variant="outline" onClick={() => setRevoking(device)}>
                              Đăng xuất
                            </Button>
                          )}
                        </li>
                      ))}
                    </ul>
                    <p className="text-xs text-muted">
                      Đang dùng {data.devices.length}/{data.maxDevices} thiết bị của gói.
                    </p>
                  </>
                )}
              </QueryView>
            </Card>
          </Section>
        </div>
        <div className="flex min-w-0 flex-col gap-6">
          <Section title="Đổi mật khẩu">
            <Card>
              <PasswordForm />
            </Card>
          </Section>
          <Section title="Xoá tài khoản">
            <Card className="flex flex-col gap-4">
              <DeleteAccount />
            </Card>
          </Section>
        </div>
      </div>
      {revoking && <RevokeDialog device={revoking} onClose={() => setRevoking(null)} />}
    </>
  )
}
