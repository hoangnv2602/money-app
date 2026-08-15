"use client";

import { useQuery } from "@tanstack/react-query";
import { categoriesApi } from "@/modules/categories/api";

export function useCategories(params?: { page?: number; pageSize?: number; search?: string }) {
  return useQuery({
    queryKey: ["categories", params],
    queryFn: () => categoriesApi.getAll(params),
  });
}