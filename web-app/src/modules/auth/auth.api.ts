"use client"

import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query"
import { http } from "@/shared/lib/http"
import { t } from "@/shared/lib/i18n"
import { withQuery } from "@/shared/lib/query"
import { getDeviceId, getSession, setSession, type SessionUser } from "@/shared/lib/session"
import { useWrite } from "@/shared/lib/useWrite"

interface LoginResponse {
  accessToken: string
  refreshToken: string
  customer?: SessionUser | null
}

export interface LoginInput {
  email: string
  password: string
  /** Thiết bị người dùng chọn đăng xuất khi đã đủ số máy của gói. */
  revokeDeviceId?: string
}

function deviceName() {
  const agent = navigator.userAgent
  const browser = /Edg\//.test(agent) ? "Edge" : /Firefox\//.test(agent) ? "Firefox" : /Chrome\//.test(agent) ? "Chrome" : /Safari\//.test(agent) ? "Safari" : t("Trình duyệt", "Browser")
  const system = /iPhone|iPad/.test(agent) ? "iOS" : /Android/.test(agent) ? "Android" : /Mac/.test(agent) ? "macOS" : /Windows/.test(agent) ? "Windows" : /Linux/.test(agent) ? "Linux" : null
  return system ? `${browser} (${system})` : browser
}

/** Đăng nhập và đăng ký đều trả về một phiên dùng được ngay. */
function useStartSession<T extends object>(path: string) {
  const client = useQueryClient()
  return useMutation({
    mutationFn: async (input: T) => {
      const data = await http.post<LoginResponse>(
        path,
        { ...input, device: { deviceId: getDeviceId(), deviceName: deviceName(), platform: "web" } },
        { auth: false },
      )
      if (!data.customer) throw new Error(t("Tài khoản quản trị không dùng được ở đây.", "Admin accounts can't be used here."))
      // Người trước có thể vừa hết phiên mà chưa đăng xuất: xoá số liệu của họ trước đã.
      client.clear()
      const { id, email, fullName } = data.customer
      setSession({ accessToken: data.accessToken, refreshToken: data.refreshToken, user: { id, email, fullName } })
    },
  })
}

export const useLogin = () => useStartSession<LoginInput>("/auth/login")

export interface RegisterInput {
  email: string
  code: string
  password: string
  fullName: string
}

export const useRegister = () => useStartSession<RegisterInput>("/auth/register")

interface CodeSent {
  resendAfterSeconds: number
  alreadyVerified: boolean
}

export const useSendRegistrationCode = () =>
  useMutation({ mutationFn: (email: string) => http.post<CodeSent>("/auth/register/code", { email }, { auth: false }) })

export const useForgotPassword = () =>
  useMutation({ mutationFn: (email: string) => http.post("/auth/forgot-password", { email }, { auth: false }) })

export const useResetPassword = () =>
  useMutation({ mutationFn: (input: { token: string; newPassword: string }) => http.post("/auth/reset-password", input, { auth: false }) })

export interface Profile {
  email: string
  fullName: string
  phoneNumber?: string | null
  emailVerified: boolean
}

export const useProfile = () =>
  useQuery({ queryKey: ["profile"], queryFn: async () => (await http.get<{ customer: Profile }>("/auth/me")).customer })

export const useUpdateProfile = () =>
  useWrite(async (input: { fullName: string; phoneNumber: string }) => {
    const { customer } = await http.put<{ customer: Profile }>("/auth/profile", input)
    const session = getSession()
    if (session) setSession({ ...session, user: { ...session.user, fullName: customer.fullName } })
  })

export const useSendEmailCode = () => useWrite<void, CodeSent>(() => http.post<CodeSent>("/auth/email-verification", {}))
export const useConfirmEmail = () => useWrite((code: string) => http.post("/auth/email-verification/confirm", { code }))

export const useChangePassword = () =>
  useMutation({
    mutationFn: (input: { currentPassword: string; newPassword: string; logoutAllDevices: boolean }) => http.post("/auth/change-password", input),
  })

export const useDeleteAccount = () =>
  useMutation({ mutationFn: (password: string) => http.post("/auth/delete-account", { password }) })

export interface Device {
  id: string
  deviceName?: string | null
  daysSinceLastSeen: number
  isCurrentDevice: boolean
}

export const useDevices = () =>
  useQuery({
    queryKey: ["devices"],
    queryFn: () => http.get<{ devices: Device[]; maxDevices: number }>(withQuery("/devices", { deviceId: getDeviceId() })),
  })

export const useRevokeDevice = (id: string) => useWrite<void, unknown>(() => http.delete(`/devices/${id}`))

/** Rời phiên ở trình duyệt này mà không gọi server: dùng khi server đã huỷ phiên rồi. */
export function useEndSession() {
  const client = useQueryClient()
  return () => {
    setSession(null)
    client.clear()
  }
}

export function useLogout() {
  const client = useQueryClient()
  return async () => {
    const refreshToken = getSession()?.refreshToken
    try {
      await http.post("/auth/logout", { refreshToken })
    } catch {
      // Mất mạng thì vẫn phải thoát được khỏi máy này.
    }
    setSession(null)
    client.clear()
  }
}
