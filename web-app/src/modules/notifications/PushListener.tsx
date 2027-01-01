"use client"

import { useQueryClient } from "@tanstack/react-query"
import { useRouter } from "next/navigation"
import { useEffect } from "react"
import { useSessionUser } from "@/shared/lib/session"
import { pushConfigured, pushOwner, pushSupported, registerPush } from "./push"

/** Giữ mã nhận thông báo luôn mới, và cập nhật trang đang mở khi có thông báo tới. */
export function PushListener() {
  const client = useQueryClient()
  const router = useRouter()
  const userId = useSessionUser()?.id
  const enabled = pushConfigured && !!userId && pushOwner.use() === userId

  useEffect(() => {
    if (!enabled || !pushSupported() || Notification.permission !== "granted") return
    registerPush().catch((error) => console.warn("Chưa làm mới được mã nhận thông báo", error))
  }, [enabled])

  useEffect(() => {
    if (!enabled || !pushSupported()) return
    const onMessage = ({ data }: MessageEvent<{ type?: string; url?: string }>) => {
      if (data?.type === "push") void client.invalidateQueries({ predicate: ({ queryKey }) => queryKey[0] !== "photo" })
      if (data?.type === "open" && data.url) router.push(data.url)
    }
    navigator.serviceWorker.addEventListener("message", onMessage)
    return () => navigator.serviceWorker.removeEventListener("message", onMessage)
  }, [enabled, client, router])

  return null
}
