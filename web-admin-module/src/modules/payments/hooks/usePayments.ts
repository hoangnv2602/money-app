"use client"

import { keepPreviousData, useMutation, useQuery, useQueryClient } from "@tanstack/react-query"
import { toast } from "sonner"
import { paymentsApi } from "@/modules/payments/api"
import type { TransferOrderQuery } from "@/modules/payments/types"

export const useBankAccount = () =>
  useQuery({ queryKey: ["payments", "bank-account"], queryFn: paymentsApi.getBankAccount })

export const useTransferOrders = (query: TransferOrderQuery) =>
  useQuery({
    queryKey: ["payments", "orders", query],
    queryFn: () => paymentsApi.getOrders(query),
    placeholderData: keepPreviousData,
  })

function usePaymentMutation<T, R>(mutationFn: (input: T) => Promise<R>, done: string) {
  const client = useQueryClient()
  return useMutation({
    mutationFn,
    onSuccess: () => toast.success(done),
    onError: (error: Error) => toast.error(error.message),
    // Cả khi lỗi: hay gặp nhất là quản trị khác vừa xử lý đơn đó, phải hiện trạng thái mới.
    onSettled: () => client.invalidateQueries({ queryKey: ["payments"] }),
  })
}

export const useUpdateBankAccount = () => usePaymentMutation(paymentsApi.updateBankAccount, "Bank account saved")
export const useConfirmOrder = () => usePaymentMutation(paymentsApi.confirm, "Payment confirmed, plan activated")
export const useRejectOrder = () => usePaymentMutation(paymentsApi.reject, "Order rejected")
