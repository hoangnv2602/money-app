"use client";

import { useQuery } from "@tanstack/react-query";
import { currenciesApi } from "@/modules/currencies/api";

export function useCurrencies(params?: { page?: number; pageSize?: number; search?: string }) {
  return useQuery({
    queryKey: ["currencies", params],
    queryFn: () => currenciesApi.getAll(params),
  });
}
