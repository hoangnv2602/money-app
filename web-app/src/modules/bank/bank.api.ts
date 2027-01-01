"use client"

import { useQuery } from "@tanstack/react-query"
import { http } from "@/shared/lib/http"
import { useWrite } from "@/shared/lib/useWrite"

export interface BankLink {
  walletId: string
  walletName: string
  lastReceivedAt?: string | null
  /** Chỉ có ngay sau khi tạo; máy chủ không giữ bản đọc được. */
  key?: string | null
}

/** Khoản ngân hàng báo, chờ xác nhận. Luôn là VND. */
export interface BankTransaction {
  id: string
  walletId: string
  walletName: string
  bankName: string
  isIncome: boolean
  amount: number
  occurredAt: string
  content: string
}

export const useBankTransactions = () =>
  useQuery({
    queryKey: ["bank-transactions"],
    queryFn: () => http.get<BankTransaction[]>("/bank-links/transactions"),
    refetchInterval: 60_000,
  })

export const useBankLinks = () => useQuery({ queryKey: ["bank-links"], queryFn: () => http.get<BankLink[]>("/bank-links") })

export const useSkipBankTransaction = () => useWrite((id: string) => http.post(`/bank-links/transactions/${id}/handled`, undefined))
export const useConnectBank = () => useWrite((walletId: string) => http.put<BankLink>(`/bank-links/${walletId}`, undefined))
export const useDisconnectBank = () => useWrite((walletId: string) => http.delete(`/bank-links/${walletId}`))
