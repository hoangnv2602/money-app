"use client"

import { useSyncExternalStore } from "react"

export interface SessionUser {
  id: string
  email: string
  fullName: string
}

export interface Session {
  accessToken: string
  refreshToken: string
  user: SessionUser
}

const SESSION_KEY = "session"
const DEVICE_KEY = "device_id"

const listeners = new Set<() => void>()
const notify = () => listeners.forEach((listener) => listener())

/** Đọc thẳng localStorage mỗi lần: tab khác có thể vừa đổi token, giữ bản nhớ là dùng token đã huỷ. */
export function getSession(): Session | null {
  if (typeof window === "undefined") return null
  try {
    return JSON.parse(localStorage.getItem(SESSION_KEY) ?? "null") as Session | null
  } catch {
    return null
  }
}

export function setSession(session: Session | null) {
  if (session) localStorage.setItem(SESSION_KEY, JSON.stringify(session))
  else localStorage.removeItem(SESSION_KEY)
  notify()
}

/** Id do trình duyệt này tự sinh một lần. API trả 400 nếu đăng nhập mà thiếu. */
export function getDeviceId(): string {
  let id = localStorage.getItem(DEVICE_KEY)
  if (!id) {
    id = crypto.randomUUID()
    localStorage.setItem(DEVICE_KEY, id)
  }
  return id
}

function subscribe(listener: () => void) {
  listeners.add(listener)
  // Đăng xuất ở tab này thì tab kia cũng phải ra màn đăng nhập.
  window.addEventListener("storage", listener)
  return () => {
    listeners.delete(listener)
    window.removeEventListener("storage", listener)
  }
}

export type AuthStatus = "pending" | "authed" | "anonymous"

/** "pending" là lúc chưa đọc được localStorage (trang dựng ở server) — chưa kết luận gì cả. */
export function useAuthStatus(): AuthStatus {
  return useSyncExternalStore<AuthStatus>(
    subscribe,
    () => (getSession() ? "authed" : "anonymous"),
    () => "pending",
  )
}

const userSnapshot = () => {
  const user = getSession()?.user
  return user ? JSON.stringify(user) : ""
}

export function useSessionUser(): SessionUser | null {
  const raw = useSyncExternalStore(subscribe, userSnapshot, () => "")
  return raw ? (JSON.parse(raw) as SessionUser) : null
}
