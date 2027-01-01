"use client"

import { keepPreviousData, useQuery } from "@tanstack/react-query"
import { http } from "@/shared/lib/http"
import { withQuery } from "@/shared/lib/query"
import { isDebt, TransactionType } from "@/shared/lib/transactionType"
import { useWrite } from "@/shared/lib/useWrite"
import { monthRange, type Month } from "@/shared/utils/month"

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
  /** Ngày hẹn trả của khoản vay/nợ, 0 giờ UTC. */
  dueDate?: string | null
  excludeFromReport: boolean
  eventId?: string | null
  counterWalletName?: string | null
  isTransfer: boolean
  isAdjustment: boolean
  createdByName?: string | null
  photoIds: string[]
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
  totalExcludedIncome: number
  totalExcludedExpense: number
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
  /** Bỏ trống = không đổi, `NO_DATE` = bỏ hạn trả. */
  dueDate?: string
  excludeFromReport: boolean
  /** Bỏ trống = không đổi. */
  eventId?: string
  /** Hoá đơn được trả bằng khoản này, kèm hạn của kỳ được trả. */
  billId?: string
  billDueDate?: string
}

/** Điền sẵn form thêm giao dịch, khi mở từ hoá đơn hay sổ nợ. */
export interface TransactionDraft {
  title?: string
  done?: string
  tab?: "expense" | "income" | "debt"
  walletId?: string | null
  categoryId?: string
  amount?: number
  note?: string
  counterparty?: string
  billId?: string
  billDueDate?: string
}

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

export interface NewPhoto {
  id: string
  blob: Blob
}

export const photoPath = (transactionId: string, photoId: string) => `/transactions/${transactionId}/photos/${photoId}`

/** `newId` sinh một lần cho mỗi lần mở form: bấm Lưu lại sau khi mạng chập chờn không ra hai khoản. */
export const useSaveTransaction = () =>
  useWrite(async ({ id, newId, input, photos = [] }: { id?: string; newId: string; input: TransactionInput; photos?: NewPhoto[] }) => {
    if (id) await http.put(`/transactions/${id}`, input)
    else await http.post("/transactions", { id: newId, ...input })

    // Giao dịch đã ghi rồi: ảnh hỏng thì nói riêng, đừng để form báo là chưa lưu được.
    const sent = await Promise.allSettled(photos.map((photo) => http.putBlob(photoPath(id ?? newId, photo.id), photo.blob)))
    return { failedPhotos: sent.filter((result) => result.status === "rejected").length }
  })

export const useDeleteTransaction = (id: string) => useWrite<void, unknown>(() => http.delete(`/transactions/${id}`))

export interface TransferInput {
  /** Hai mã sinh sẵn, để gửi lại không thành hai lần chuyển. */
  outgoingId: string
  incomingId: string
  fromWalletId: string
  toWalletId: string
  amount: number
  /** Chỉ gửi khi hai ví khác loại tiền. */
  receivedAmount?: number
  transactionDate: string
  note?: string
}

export const useCreateTransfer = () => useWrite((input: TransferInput) => http.post("/transactions/transfer", input))
