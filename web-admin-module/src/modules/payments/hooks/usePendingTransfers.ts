"use client"

import { useEffect } from "react"
import { useQuery, useQueryClient } from "@tanstack/react-query"
import { paymentsApi } from "@/modules/payments/api"
import { TransferOrderStatus } from "@/modules/payments/types"
import { ApiError } from "@/shared/lib"
import { notificationSignalR } from "@/shared/notifications/notification.signalr"
import { notificationStore } from "@/shared/notifications/notification.store"

/**
 * Số đơn đang chờ đối chiếu, và đưa đơn mới vào chuông thông báo.
 *
 * Tin SignalR chỉ báo "có đơn mới" chứ không kèm nội dung, dữ liệu luôn lấy qua API: người không
 * có quyền xem thanh toán thì không thấy gì, và đơn đến lúc không ai mở trang vẫn hiện khi vào lại.
 */
export function usePendingTransfers(): number {
  const client = useQueryClient()
  const { data } = useQuery({
    queryKey: ["payments", "pending"],
    queryFn: () => paymentsApi.getOrders({ page: 1, pageSize: 50, status: String(TransferOrderStatus.Reported) }),
    retry: false,
    refetchInterval: ({ state }) => (state.error instanceof ApiError && state.error.status === 403 ? false : 60_000),
  })

  useEffect(
    () => notificationSignalR.on("transfer_reported", () => client.invalidateQueries({ queryKey: ["payments"] })),
    [client],
  )

  useEffect(() => {
    if (data) notificationStore.addTransfers(data.items)
  }, [data])

  return data?.total ?? 0
}
