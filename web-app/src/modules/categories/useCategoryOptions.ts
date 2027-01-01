"use client"

import { useQuery } from "@tanstack/react-query"
import { useCallback } from "react"
import { http } from "@/shared/lib/http"
import { localSetting } from "@/shared/lib/localSetting"
import type { Category } from "./categories.api"
import { categoryOptions } from "./categoryOptions"

const setting = localSetting("category_sort")
const FREQUENT = "frequency"

export const setCategorySort = (byUse: boolean) => setting.set(byUse ? FREQUENT : null)
export const useSortByUse = () => setting.use() === FREQUENT

/** `categoryOptions` xếp theo cách người dùng chọn ở trang Danh mục. */
export function useCategoryOptions() {
  const byUse = useSortByUse()
  const { data: usage } = useQuery({
    queryKey: ["categories", "usage"],
    queryFn: () => http.get<Record<string, number>>("/categories/usage"),
    enabled: byUse,
  })
  return useCallback((categories: Category[]) => categoryOptions(categories, byUse ? usage : undefined), [byUse, usage])
}
