"use client"

import { useQuery } from "@tanstack/react-query"
import { http } from "@/shared/lib/http"
import { useWrite } from "@/shared/lib/useWrite"

export interface Category {
  id: string
  customerId?: string | null
  isSystem: boolean
  name: string
  color: string
  icon: string
  categoryGroupId: string
  categoryGroupName?: string | null
  parentCategoryId?: string | null
  parentCategoryName?: string | null
  transactionType: number
  isActive: boolean
}

export const useCategories = () =>
  useQuery({ queryKey: ["categories"], queryFn: () => http.get<Category[]>("/categories") })

export interface CategoryGroup {
  id: string
  name: string
  categories: Category[]
}

export const useCategoryGroups = () =>
  useQuery({ queryKey: ["categories", "groups"], queryFn: () => http.get<CategoryGroup[]>("/categories/groups") })

interface CategoryInput {
  name: string
  icon: string
  color: string
  parentCategoryId?: string
}

export const useCreateCategory = () =>
  useWrite((input: CategoryInput & { id: string; categoryGroupId: string; transactionType: number }) =>
    http.post<Category>("/categories", input),
  )
export const useUpdateCategory = () =>
  useWrite(({ id, input }: { id: string; input: CategoryInput & { isActive: boolean } }) => http.put<Category>(`/categories/${id}`, input))
export const useMergeCategory = (id: string) =>
  useWrite((targetCategoryId: string) => http.post<Category>(`/categories/${id}/merge`, { targetCategoryId }))
export const useDeleteCategory = (id: string) => useWrite<void, unknown>(() => http.delete(`/categories/${id}`))
