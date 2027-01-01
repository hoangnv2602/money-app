"use client"

import { useQuery } from "@tanstack/react-query"
import { ApiError, http } from "@/shared/lib/http"
import { t } from "@/shared/lib/i18n"
import { useWrite } from "@/shared/lib/useWrite"

export const PERMISSIONS = [
  { value: 1, label: t("Chỉ xem", "View only"), hint: t("Xem số dư và giao dịch, không thay đổi được gì.", "See the balance and transactions, without changing anything.") },
  { value: 2, label: t("Được ghi giao dịch", "Can record transactions"), hint: t("Ghi giao dịch mới, và sửa, xoá những giao dịch do chính họ ghi.", "Record new transactions, and edit or delete the ones they recorded.") },
]
export const permissionLabel = (permission: number) => PERMISSIONS.find((item) => item.value === permission)?.label

export interface WalletShare {
  id: string
  email: string
  name?: string | null
  permission: number
  isAccepted: boolean
}

export interface WalletInvitation {
  id: string
  walletName: string
  ownerName: string
  ownerEmail: string
  permission: number
}

export const useWalletShares = (walletId: string) =>
  useQuery({ queryKey: ["wallet-shares", walletId], queryFn: () => http.get<WalletShare[]>(`/wallets/${walletId}/shares`) })

export const useInvitations = () =>
  useQuery({
    queryKey: ["wallet-invitations"],
    queryFn: async () => {
      try {
        return await http.get<WalletInvitation[]>("/wallet-shares/invitations")
      } catch (error) {
        // Null là email chưa xác minh: trang ví nhắc xác minh thay vì báo lỗi.
        if (error instanceof ApiError && error.status === 403) return null
        throw error
      }
    },
  })

export const useInvite = (walletId: string) =>
  useWrite((input: { email: string; permission: number }) => http.post<WalletShare>(`/wallets/${walletId}/shares`, input))
export const useChangePermission = () =>
  useWrite(({ id, permission }: { id: string; permission: number }) => http.put<WalletShare>(`/wallet-shares/${id}`, { permission }))
/** Chủ ví gỡ người hoặc huỷ lời mời, và người được mời từ chối, đều là xoá lượt chia sẻ. */
export const useDeleteShare = () => useWrite((id: string) => http.delete(`/wallet-shares/${id}`))
export const useAcceptInvitation = () => useWrite((id: string) => http.post(`/wallet-shares/${id}/accept`, {}))
export const useLeaveWallet = () => useWrite((walletId: string) => http.delete(`/wallets/${walletId}/shares/mine`))
