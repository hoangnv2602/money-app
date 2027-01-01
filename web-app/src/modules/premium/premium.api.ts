"use client"

import { useQuery } from "@tanstack/react-query"
import { http } from "@/shared/lib/http"
import { useWrite } from "@/shared/lib/useWrite"

export interface Plan {
  id: string
  name: string
  description?: string | null
  price: number
  discountedPrice?: number | null
  durationDays: number
  maxDevices: number
}

export interface Subscription {
  planName: string
  endDate: string
}

/** Trùng số với `TransferOrderStatus` bên api/. */
export const OrderStatus = { Pending: 1, Reported: 2, Paid: 3, Rejected: 4 } as const

export interface TransferOrder {
  subscriptionPlanId: string
  id: string
  planName: string
  code: string
  amount: number
  status: number
  processedAt?: string | null
}

export interface TransferInfo {
  /** Null khi công ty chưa nhận chuyển khoản. */
  bankAccount: { bankName: string; accountNumber: string; accountName: string } | null
  latestOrder: TransferOrder | null
  /** Nội dung mã QR server đã dựng sẵn, chỉ việc vẽ. */
  qrContent?: string | null
}

export const usePlans = () =>
  useQuery({ queryKey: ["plans"], queryFn: () => http.get<Plan[]>("/subscriptions/plans/active?category=App") })

export const useMySubscription = () =>
  // 204 là chưa có gói; react-query không nhận undefined nên đổi thành null.
  useQuery({ queryKey: ["my-subscription"], queryFn: async () => (await http.get<Subscription | undefined>("/subscriptions/me")) ?? null })

export const useTransferInfo = () =>
  useQuery({
    queryKey: ["transfer-info"],
    queryFn: () => http.get<TransferInfo>("/payments/transfer"),
    // Quản trị xác nhận tay, khách ngồi chờ ngay ở trang này thì phải tự thấy gói đã mở.
    refetchInterval: (query) => (query.state.data?.latestOrder?.status === OrderStatus.Reported ? 30_000 : false),
  })

export const useCreateOrder = () =>
  useWrite((subscriptionPlanId: string) => http.post<TransferOrder>("/payments/transfer/orders", { subscriptionPlanId }))

export const useReportTransferred = () =>
  useWrite((orderId: string) => http.post<TransferOrder>(`/payments/transfer/orders/${orderId}/report`, {}))
