"use client"

import { useSyncExternalStore } from "react"

/**
 * Một cài đặt lưu theo trình duyệt chứ không theo tài khoản, giống app lưu theo máy.
 * Đổi ở tab này thì các tab khác cũng đổi theo.
 */
export function localSetting(key: string) {
  const listeners = new Set<() => void>()
  const subscribe = (listener: () => void) => {
    listeners.add(listener)
    window.addEventListener("storage", listener)
    return () => {
      listeners.delete(listener)
      window.removeEventListener("storage", listener)
    }
  }

  return {
    set(value: string | null) {
      if (value === null) localStorage.removeItem(key)
      else localStorage.setItem(key, value)
      listeners.forEach((listener) => listener())
    },
    use: () =>
      useSyncExternalStore(
        subscribe,
        () => localStorage.getItem(key),
        () => null,
      ),
  }
}
