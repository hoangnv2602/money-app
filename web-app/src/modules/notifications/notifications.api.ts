"use client"

import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query"
import { http } from "@/shared/lib/http"

export interface AppNotification {
  id: string
  /** Cùng giá trị với `type` trong thông báo đẩy. */
  type: string
  relatedId?: string | null
  title: string
  body: string
  createdAt: string
  isRead: boolean
}

const KEY = ["notifications"]

/** Trình duyệt chưa cho phép thông báo thì không có gì báo tin mới, nên tự hỏi lại mỗi phút. */
export const useNotifications = () =>
  useQuery({ queryKey: KEY, queryFn: () => http.get<AppNotification[]>("/notifications"), refetchInterval: 60_000 })

export function useMarkNotificationsRead() {
  const client = useQueryClient()
  return useMutation({
    mutationFn: (upTo: string) => http.put<void>("/notifications/read", { upTo }),
    onSuccess: () => client.invalidateQueries({ queryKey: KEY }),
  })
}
