"use client";

import { useQuery } from "@tanstack/react-query";
import { productsApi } from "@/modules/products/api";

export function useProducts(params?: { page?: number; pageSize?: number; search?: string }) {
  return useQuery({
    queryKey: ["products", params],
    queryFn: () => productsApi.getAll(params),
  });
}