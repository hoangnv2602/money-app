"use client"

import { useQuery } from "@tanstack/react-query"
import { useMemo } from "react"
import type { Category } from "@/modules/categories"
import { http } from "@/shared/lib/http"
import { withQuery } from "@/shared/lib/query"
import { categoryGuesser } from "./guessCategory"
import type { Transaction } from "./transactions.api"

/** Đoán danh mục từ ghi chú, theo từ khoá và 100 giao dịch gần nhất. */
export function useCategoryGuesser(categories: Category[], enabled: boolean) {
  const { data } = useQuery({
    queryKey: ["transactions", "recent"],
    queryFn: () => http.getPaged<Transaction>(withQuery("/transactions", { page: 1, pageSize: 100 })),
    enabled,
  })
  return useMemo(() => categoryGuesser(categories, data?.items ?? []), [categories, data])
}
