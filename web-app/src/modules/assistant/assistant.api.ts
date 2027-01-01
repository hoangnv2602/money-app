"use client"

import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query"
import { http } from "@/shared/lib/http"

export interface AssistantStatus {
  /** false khi máy chủ chưa bật AI: ẩn hết lối vào. */
  isAvailable: boolean
  isPremium: boolean
  hasConsented: boolean
  receiptsLeft: number
  questionsLeft: number
}

export interface Message {
  fromUser: boolean
  text: string
}

/** Chỗ nào đọc không rõ thì null. */
export interface Receipt {
  amount: number | null
  currency: string | null
  /** Dạng `2026-12-31`. */
  date: string | null
  merchant: string | null
  categoryId: string | null
}

/** Bằng `AssistantService.MaxQuestionLength` bên api/. */
export const MAX_QUESTION = 1000

const STATUS = ["assistant-status"]

export const useAssistantStatus = () => useQuery({ queryKey: STATUS, queryFn: () => http.get<AssistantStatus>("/assistant/status") })

export function useSetConsent() {
  const client = useQueryClient()
  return useMutation({
    mutationFn: (accepted: boolean) => http.put<AssistantStatus>("/assistant/consent", { accepted }),
    onSuccess: (status) => client.setQueryData(STATUS, status),
  })
}

/** Không dùng `useWrite`: hỏi và đọc ảnh không đổi gì trong sổ. */
export const useAsk = () =>
  useMutation({ mutationFn: (messages: Message[]) => http.post<{ text: string; questionsLeft: number }>("/assistant/ask", { messages }) })

export const useReadReceipt = () => useMutation({ mutationFn: (photo: Blob) => http.postBlob<Receipt>("/assistant/receipt", photo) })
