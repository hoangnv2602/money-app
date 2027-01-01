"use client"

import { useMutation } from "@tanstack/react-query"
import { http } from "./http"
import { withQuery } from "./query"

/**
 * Chỉ để điền sẵn ô số tiền lúc nhập, người dùng sửa lại được. Không dùng để cộng hay quy đổi số đã lưu.
 * Trả chuỗi vì ô số tiền giữ giá trị dạng chuỗi.
 */
export const useConvert = () =>
  useMutation({
    mutationFn: async ({ amount, from, to }: { amount: number; from: string; to: string }) => {
      const { rate } = await http.get<{ rate: number }>(withQuery("/exchange-rates", { from, to }))
      const digits = to === "VND" ? 0 : 2
      return String(Number((amount * rate).toFixed(digits)))
    },
  })
