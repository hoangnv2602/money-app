"use client"

import { useQuery } from "@tanstack/react-query"
import { http } from "@/shared/lib/http"
import { useWrite } from "@/shared/lib/useWrite"

export const WalletType = { Cash: 1, Bank: 2, EWallet: 3, Savings: 4, Credit: 5 } as const

export interface Wallet {
  id: string
  customerId: string
  name: string
  balance: number
  initialBalance: number
  currency: string
  color: string
  /** Null là chưa chọn, hiện theo tên và loại ví. */
  icon?: string | null
  walletType: number
  bankName?: string | null
  note?: string | null
  isDefault: boolean
  createdAt: string
  isActive: boolean
  sortOrder?: number | null
  excludeFromTotal: boolean
  targetAmount?: number | null
  targetDate?: string | null
  progressPercent?: number | null
  remainingAmount?: number | null
  daysLeft?: number | null
  monthlyContributionNeeded?: number | null
  /** 1 đang thực hiện, 2 hoàn thành, 3 quá hạn. */
  goalStatus?: number | null
  /** Ba trường của thẻ tín dụng. Số đang nợ là phần âm của `balance`. */
  creditLimit?: number | null
  statementDay?: number | null
  paymentDueDay?: number | null
  availableCredit?: number | null
  /** Hạn trả gần nhất, dạng `2026-12-10`. */
  nextDueDate?: string | null
  /** Danh mục không dùng ở ví này. */
  hiddenCategoryIds: string[]
  /** Có giá trị nghĩa là ví của người khác chia sẻ: 1 chỉ xem, 2 được ghi. */
  sharePermission?: number | null
  ownerName?: string | null
  /** Ví có khoản do người khác ghi. */
  hasOtherRecorders?: boolean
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

export const useCurrencies = () =>
  useQuery({ queryKey: ["currencies"], queryFn: () => http.get<{ code: string; name: string }[]>("/currencies"), staleTime: Infinity })

/** Trường nào thiếu nghĩa là không đổi. */
export interface UpdateWalletInput {
  name?: string
  icon?: string
  bankName?: string
  note?: string
  initialBalance?: number
  excludeFromTotal?: boolean
  /** 0 là bỏ mục tiêu. */
  targetAmount?: number
  targetDate?: string
  creditLimit?: number
  /** 0 là bỏ. */
  statementDay?: number
  paymentDueDay?: number
  isActive?: boolean
  hiddenCategoryIds?: string[]
  sortOrder?: number
}

export interface CreateWalletInput extends UpdateWalletInput {
  id: string
  name: string
  currency: string
  color: string
  walletType: number
}

export const useCreateWallet = () => useWrite((input: CreateWalletInput) => http.post<Wallet>("/wallets", input))
export const useUpdateWallet = () =>
  useWrite(({ id, input }: { id: string; input: UpdateWalletInput }) => http.put<Wallet>(`/wallets/${id}`, input))
/** `wallets` là thứ tự mới, chỉ gửi những ví đổi chỗ. */
export const useReorderWallets = () =>
  useWrite(async (wallets: Wallet[]) => {
    for (const [sortOrder, wallet] of wallets.entries()) {
      if (wallet.sortOrder !== sortOrder) await http.put(`/wallets/${wallet.id}`, { sortOrder })
    }
  })
export const useDeleteWallet = (id: string) => useWrite<void, unknown>(() => http.delete(`/wallets/${id}`))
