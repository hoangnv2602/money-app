"use client"

import { useQuery } from "@tanstack/react-query"
import { http } from "@/shared/lib/http"

export interface Wallet {
  id: string
  customerId: string
  name: string
  balance: number
  currency: string
  color: string
  walletType: number
  bankName?: string | null
  isDefault: boolean
  isActive: boolean
  excludeFromTotal: boolean
  targetAmount?: number | null
  progressPercent?: number | null
  remainingAmount?: number | null
  daysLeft?: number | null
  /** Có giá trị nghĩa là ví của người khác chia sẻ: 1 chỉ xem, 2 được ghi. */
  sharePermission?: number | null
  ownerName?: string | null
}

export interface WalletSummary {
  totals: { currency: string; total: number; walletCount: number }[]
  excludedWalletCount: number
}

export const isShared = (wallet: Wallet) => wallet.sharePermission != null
export const canWrite = (wallet: Wallet) => wallet.sharePermission !== 1

export const useWallets = () =>
  useQuery({ queryKey: ["wallets"], queryFn: () => http.get<Wallet[]>("/wallets") })

export const useWalletSummary = () =>
  useQuery({ queryKey: ["wallets", "summary"], queryFn: () => http.get<WalletSummary>("/wallets/summary") })
