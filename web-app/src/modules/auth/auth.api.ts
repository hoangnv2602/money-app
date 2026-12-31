"use client"

import { useMutation, useQueryClient } from "@tanstack/react-query"
import { http } from "@/shared/lib/http"
import { getDeviceId, getSession, setSession, type SessionUser } from "@/shared/lib/session"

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
  const browser = /Edg\//.test(agent) ? "Edge" : /Firefox\//.test(agent) ? "Firefox" : /Chrome\//.test(agent) ? "Chrome" : /Safari\//.test(agent) ? "Safari" : "Trình duyệt"
  const system = /iPhone|iPad/.test(agent) ? "iOS" : /Android/.test(agent) ? "Android" : /Mac/.test(agent) ? "macOS" : /Windows/.test(agent) ? "Windows" : /Linux/.test(agent) ? "Linux" : null
  return system ? `${browser} (${system})` : browser
}

export function useLogin() {
  const client = useQueryClient()
  return useMutation({
    mutationFn: async (input: LoginInput) => {
      const data = await http.post<LoginResponse>(
        "/auth/login",
        { ...input, device: { deviceId: getDeviceId(), deviceName: deviceName(), platform: "web" } },
        { auth: false },
      )
      if (!data.customer) throw new Error("Tài khoản quản trị không dùng được ở đây.")
      // Người trước có thể vừa hết phiên mà chưa đăng xuất: xoá số liệu của họ trước đã.
      client.clear()
      const { id, email, fullName } = data.customer
      setSession({ accessToken: data.accessToken, refreshToken: data.refreshToken, user: { id, email, fullName } })
    },
  })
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
