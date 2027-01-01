"use client"

import { useMutation, useQueryClient } from "@tanstack/react-query"

/**
 * Mọi lần ghi đều nạp lại tất cả: một thay đổi đổi cả số dư, tổng, ngân sách lẫn báo cáo, liệt kê là thiếu.
 * Trừ ảnh: nội dung một ảnh không bao giờ đổi, mà ảnh vừa bỏ thì tải lại chỉ nhận 404.
 */
export function useWrite<T, R>(write: (input: T) => Promise<R>) {
  const client = useQueryClient()
  return useMutation({ mutationFn: write, onSuccess: () => client.invalidateQueries({ predicate: ({ queryKey }) => queryKey[0] !== "photo" }) })
}
