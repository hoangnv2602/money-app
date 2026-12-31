"use client"

import { useQuery } from "@tanstack/react-query"
import { http } from "@/shared/lib/http"

export interface Category {
  id: string
  customerId?: string | null
  isSystem: boolean
  name: string
  color: string
  icon: string
  parentCategoryId?: string | null
  transactionType: number
  isActive: boolean
}

export const useCategories = () =>
  useQuery({ queryKey: ["categories"], queryFn: () => http.get<Category[]>("/categories") })
