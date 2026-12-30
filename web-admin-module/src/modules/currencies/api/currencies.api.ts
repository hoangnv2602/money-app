import { http, withQuery } from "@/shared/lib";
import type { Currency } from "@/modules/currencies/types";

export const currenciesApi = {
  getAll: (params?: { page?: number; pageSize?: number; search?: string }) =>
    http.getPaged<Currency>(withQuery("/api/currencies/admin", params)),
  getById: (id: string) => http.get<Currency>(`/api/currencies/${id}`),
  create: (data: unknown) => http.post<Currency>("/api/currencies", data),
  update: (id: string, data: unknown) => http.put<Currency>(`/api/currencies/${id}`, data),
  delete: (id: string) => http.delete(`/api/currencies/${id}`),
};
