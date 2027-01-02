"use client"

import { ArrowLeft } from "lucide-react"
import Link from "next/link"
import { useState } from "react"
import { toast } from "sonner"
import { AppIcon } from "@/modules/categories"
import { ConfirmDialog } from "@/shared/components/ConfirmDialog"
import { Toggle } from "@/shared/components/FormDialog"
import { PageHeader } from "@/shared/components/PageHeader"
import { Card, QueryView, Section } from "@/shared/components/states"
import { en, t } from "@/shared/lib/i18n"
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
        save.mutate({ fullName: fullName.trim(), phoneNumber: phoneNumber.trim() }, { onSuccess: () => toast.success(t("Đã lưu thay đổi.", "Changes saved.")) })
      }}
    >
      <Field label={t("Họ tên", "Full name")}>
        {(props) => <Input {...props} required maxLength={100} autoComplete="name" value={fullName} onChange={(event) => setFullName(event.target.value)} />}
      </Field>
      <Field label={t("Số điện thoại", "Phone number")}>
        {(props) => <Input {...props} type="tel" maxLength={20} autoComplete="tel" value={phoneNumber} onChange={(event) => setPhoneNumber(event.target.value)} />}
      </Field>
      <FormError error={save.error} />
      <Button type="submit" className="self-start" disabled={!changed || !fullName.trim() || save.isPending}>
        {save.isPending ? t("Đang lưu…", "Saving…") : t("Lưu", "Save")}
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
        <span className={profile.emailVerified ? "text-income" : "text-warning"}>{profile.emailVerified ? t("Đã xác minh", "Verified") : t("Chưa xác minh", "Not verified")}</span>
      </div>
      {!profile.emailVerified && (
        <form
          className="flex flex-col gap-3"
          onSubmit={(event) => {
            event.preventDefault()
            confirm.mutate(code.trim(), { onSuccess: () => toast.success(t("Đã xác minh email.", "Email verified.")) })
          }}
        >
          <p className="text-xs text-muted">{t("Cần xác minh để chia sẻ ví và nhận lời mời dùng chung ví.", "Needed to share wallets and receive wallet invitations.")}</p>
          {send.isSuccess && (
            <div className="flex gap-2">
              <Input
                aria-label={t("Mã xác minh", "Verification code")}
                placeholder={t("Mã 6 số trong email", "6-digit code from the email")}
                inputMode="numeric"
                autoComplete="one-time-code"
                maxLength={6}
                value={code}
                onChange={(event) => setCode(event.target.value)}
              />
              <Button type="submit" className="h-11" disabled={code.trim().length !== 6 || confirm.isPending}>
                {t("Xác minh", "Verify")}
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
            {left > 0 ? t(`Gửi lại mã sau ${left} giây`, en`Resend code in ${left} seconds`) : send.isSuccess ? t("Gửi lại mã", "Resend code") : t("Gửi mã xác minh", "Send verification code")}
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
            ? t(`Mật khẩu phải có ít nhất ${MIN_PASSWORD} ký tự.`, en`Password must be at least ${MIN_PASSWORD} characters.`)
            : form.next !== form.repeat
              ? t("Hai lần nhập mật khẩu không giống nhau.", "The two passwords don't match.")
              : undefined
        setInvalid(problem)
        if (problem) return
        change.mutate(
          { currentPassword: form.current, newPassword: form.next, logoutAllDevices: everywhere },
          {
            onSuccess: () => {
              toast.success(everywhere ? t("Đã đổi mật khẩu. Hãy đăng nhập lại.", "Password changed. Please log in again.") : t("Đã đổi mật khẩu.", "Password changed."))
              // Server vừa huỷ mọi phiên, kể cả phiên này.
              if (everywhere) endSession()
              else setForm({ current: "", next: "", repeat: "" })
            },
          },
        )
      }}
    >
      <Field label={t("Mật khẩu hiện tại", "Current password")}>{(props) => <Input {...props} {...field("current", "current-password")} />}</Field>
      <Field label={t("Mật khẩu mới", "New password")} error={invalid}>
        {(props) => <Input {...props} {...field("next", "new-password")} />}
      </Field>
      <Field label={t("Nhập lại mật khẩu mới", "Repeat new password")}>{(props) => <Input {...props} {...field("repeat", "new-password")} />}</Field>
      <Toggle
        label={t("Đăng xuất mọi thiết bị", "Log out all devices")}
        hint={t("Nên bật nếu bạn nghĩ người khác đã biết mật khẩu cũ.", "Turn this on if you think someone else knows your old password.")}
        checked={everywhere}
        onChange={(event) => setEverywhere(event.target.checked)}
      />
      <FormError error={change.error} />
      <Button type="submit" className="self-start" disabled={change.isPending}>
        {change.isPending ? t("Đang lưu…", "Saving…") : t("Đổi mật khẩu", "Change password")}
      </Button>
    </form>
  )
}

function RevokeDialog({ device, onClose }: { device: Device; onClose: () => void }) {
  const revoke = useRevokeDevice(device.id)
  return (
    <ConfirmDialog
      title={t("Đăng xuất thiết bị", "Log out device")}
      message={t(`Đăng xuất ${device.deviceName || "thiết bị này"}? Giao dịch chưa kịp đồng bộ trên máy đó sẽ gửi lên khi đăng nhập lại.`, en`Log out ${device.deviceName || t("thiết bị này", "this device")}? Transactions not yet synced on that device will be sent the next time it logs in.`)}
      action={t("Đăng xuất", "Log out")}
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
        {t("Xoá tài khoản", "Delete account")}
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
            toast.success(t("Đã xoá tài khoản.", "Account deleted."))
            endSession()
          },
        })
      }}
    >
      <p className="text-sm">
        {t("Toàn bộ ví, giao dịch, ngân sách và ảnh của bạn sẽ bị xoá vĩnh viễn, không lấy lại được. Người đang dùng chung ví của bạn cũng mất quyền xem. Nên xuất dữ liệu ra file trước.", "All your wallets, transactions, budgets and photos will be permanently deleted and can't be recovered. People sharing your wallets will lose access too. We suggest exporting your data first.")}
      </p>
      <Field label={t("Mật khẩu", "Password")}>
        {(props) => <Input {...props} type="password" required autoComplete="current-password" value={password} onChange={(event) => setPassword(event.target.value)} />}
      </Field>
      <p className="text-xs text-muted">{t("Tài khoản tạo bằng Google chưa có mật khẩu: hãy đặt một mật khẩu ở trang Quên mật khẩu trước.", "Accounts created with Google don't have a password: set one on the Forgot password page first.")}</p>
      <Toggle label={t("Tôi hiểu dữ liệu không lấy lại được", "I understand the data can't be recovered")} checked={sure} onChange={(event) => setSure(event.target.checked)} />
      <FormError error={remove.error} />
      <div className="flex gap-2">
        <Button variant="outline" onClick={() => setOpen(false)}>
          {t("Giữ tài khoản", "Keep account")}
        </Button>
        <Button type="submit" variant="danger" disabled={!sure || !password || remove.isPending}>
          {remove.isPending ? t("Đang xoá…", "Deleting…") : t("Xoá vĩnh viễn", "Delete permanently")}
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
        <ArrowLeft className="size-4" /> {t("Cài đặt", "Settings")}
      </Link>
      <PageHeader title={t("Tài khoản", "Account")} />
      <div className="grid items-start gap-6 lg:grid-cols-2">
        <div className="flex min-w-0 flex-col gap-6">
          <Section title={t("Hồ sơ", "Profile")}>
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
          <Section title={t("Thiết bị đang đăng nhập", "Logged-in devices")}>
            <Card className="flex flex-col gap-3">
              <QueryView query={devices} rows={2}>
                {(data) => (
                  <>
                    <ul className="flex flex-col divide-y">
                      {data.devices.map((device) => (
                        <li key={device.id} className="flex items-center gap-3 py-2.5 text-sm">
                          <AppIcon name="computer" className="size-9" />
                          <span className="min-w-0 flex-1">
                            <span className="block truncate font-medium">{device.deviceName || t("Thiết bị không rõ tên", "Unnamed device")}</span>
                            <span className="block text-xs text-muted">{device.isCurrentDevice ? t("Trình duyệt này", "This browser") : lastSeen(device.daysSinceLastSeen)}</span>
                          </span>
                          {!device.isCurrentDevice && (
                            <Button variant="outline" onClick={() => setRevoking(device)}>
                              {t("Đăng xuất", "Log out")}
                            </Button>
                          )}
                        </li>
                      ))}
                    </ul>
                    <p className="text-xs text-muted">{t(`Đang dùng ${data.devices.length}/${data.maxDevices} thiết bị của gói.`, en`Using ${data.devices.length} of the ${data.maxDevices} devices in your plan.`)}</p>
                  </>
                )}
              </QueryView>
            </Card>
          </Section>
        </div>
        <div className="flex min-w-0 flex-col gap-6">
          <Section title={t("Đổi mật khẩu", "Change password")}>
            <Card>
              <PasswordForm />
            </Card>
          </Section>
          <Section title={t("Xoá tài khoản", "Delete account")}>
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
