"use client"

import { useMutation, useQueryClient } from "@tanstack/react-query"

/** Mọi lần ghi đều nạp lại tất cả: một thay đổi đổi cả số dư, tổng, ngân sách lẫn báo cáo, liệt kê là thiếu. */
export function useWrite<T, R>(write: (input: T) => Promise<R>) {
  const client = useQueryClient()
  return useMutation({ mutationFn: write, onSuccess: () => client.invalidateQueries() })
}
