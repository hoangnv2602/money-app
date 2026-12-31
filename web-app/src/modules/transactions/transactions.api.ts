"use client"

import { keepPreviousData, useMutation, useQuery, useQueryClient } from "@tanstack/react-query"
import { http } from "@/shared/lib/http"
import { withQuery } from "@/shared/lib/query"
import { monthRange, type Month } from "@/shared/utils/month"

export const TransactionType = {
  Income: 1, Expense: 2, Debt: 3, TransferOut: 4, TransferIn: 5, DebtOut: 6, AdjustmentIncrease: 7, AdjustmentDecrease: 8,
} as const

export interface Transaction {
  id: string
  walletId: string
  walletName?: string | null
  categoryId?: string | null
  categoryName?: string | null
  categoryIcon?: string | null
  categoryColor?: string | null
  description: string
  amount: number
  transactionType: number
  transactionDate: string
  note?: string | null
  counterparty?: string | null
  counterWalletName?: string | null
  isTransfer: boolean
  isAdjustment: boolean
  createdByName?: string | null
}

export interface TransactionTotals {
  currency: string
  totalIncome: number
  totalExpense: number
  netAmount: number
  totalTransferIn: number
  totalTransferOut: number
  totalAdjustmentIncrease: number
  totalAdjustmentDecrease: number
  transactionCount: number
}

export interface TransactionInput {
  walletId: string
  categoryId: string
  description: string
  amount: number
  transactionType: number
  transactionDate: string
  note: string
  counterparty: string
}

export const isDebt = (type: number) => type === TransactionType.Debt || type === TransactionType.DebtOut

export const isIncoming = (type: number) =>
  type === TransactionType.Income || type === TransactionType.Debt ||
  type === TransactionType.TransferIn || type === TransactionType.AdjustmentIncrease

export function titleOf(tx: Transaction): string {
  if (tx.isTransfer) return tx.transactionType === TransactionType.TransferOut ? "Chuyển tiền" : "Nhận tiền"
  if (tx.isAdjustment) return "Điều chỉnh số dư"
  return tx.categoryName?.trim() || tx.description || "Giao dịch"
}

/** Dòng phụ, theo đúng `Transaction.subtitle` bên app. */
export function subtitleOf(tx: Transaction): string {
  const counter = tx.counterWalletName?.trim()
  const text = tx.note?.trim() || (tx.isTransfer ? "" : tx.description.trim())
  return [
    tx.isTransfer && counter && `${tx.transactionType === TransactionType.TransferOut ? "Đến" : "Từ"} ${counter}`,
    isDebt(tx.transactionType) && tx.counterparty,
    text !== titleOf(tx) && text,
    tx.walletName,
    tx.createdByName && `${tx.createdByName} ghi`,
  ].filter(Boolean).join(" • ")
}

export const PAGE_SIZE = 50

export const useTransactions = (month: Month, walletId: string | null, page: number) =>
  useQuery({
    queryKey: ["transactions", month, walletId, page],
    queryFn: () =>
      http.getPaged<Transaction>(withQuery("/transactions", { ...monthRange(month), walletId, page, pageSize: PAGE_SIZE })),
    // Chỉ giữ trang cũ khi lật trang trong cùng bộ lọc. Đổi tháng mà còn hiện tháng trước là sai số.
    placeholderData: (previous, query) =>
      query && JSON.stringify(query.queryKey.slice(0, 3)) === JSON.stringify(["transactions", month, walletId])
        ? keepPreviousData(previous)
        : undefined,
  })

export const useTotals = (month: Month, walletId: string | null) =>
  useQuery({
    queryKey: ["transactions", "totals", month, walletId],
    queryFn: () => http.get<TransactionTotals>(withQuery("/transactions/totals", { ...monthRange(month), walletId })),
  })

/** Một giao dịch làm đổi số dư, tổng, ngân sách và báo cáo, nên nạp lại tất cả thay vì liệt kê thiếu. */
function useRefreshAll() {
  const client = useQueryClient()
  return () => client.invalidateQueries()
}

export function useSaveTransaction() {
  const refresh = useRefreshAll()
  return useMutation({
    // `newId` sinh một lần cho mỗi lần mở form: bấm Lưu lại sau khi mạng chập chờn không ra hai khoản.
    mutationFn: ({ id, newId, input }: { id?: string; newId: string; input: TransactionInput }) =>
      id
        ? http.put<Transaction>(`/transactions/${id}`, input)
        : http.post<Transaction>("/transactions", { id: newId, ...input }),
    onSuccess: refresh,
  })
}

export function useDeleteTransaction() {
  const refresh = useRefreshAll()
  return useMutation({ mutationFn: (id: string) => http.delete(`/transactions/${id}`), onSuccess: refresh })
}
