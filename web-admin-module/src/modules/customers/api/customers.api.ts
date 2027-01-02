import { http } from "@/shared/lib";
import type { Customer } from "@/modules/customers/types";

export const customersApi = {
  getAll: (params?: { page?: number; pageSize?: number; search?: string; status?: string }) => {
    const searchParams = new URLSearchParams();
    if (params?.page) searchParams.set("page", params.page.toString());
    if (params?.pageSize) searchParams.set("pageSize", params.pageSize.toString());
    if (params?.search) searchParams.set("search", params.search);
    if (params?.status && params.status !== "all") searchParams.set("status", params.status);
    const query = searchParams.toString();
    return http.getPaged<Customer>(`/api/customers${query ? `?${query}` : ""}`);
  },
  getById: (id: string) => http.get<Customer>(`/api/customers/${id}`),
  create: (data: unknown) => http.post<Customer>("/api/customers", data),
  update: (id: string, data: unknown) => http.put<Customer>(`/api/customers/${id}`, data),
  setStatus: (id: string, isActive: boolean) => http.put<Customer>(`/api/customers/${id}/status`, { isActive }),
  delete: (id: string) => http.delete(`/api/customers/${id}`),
};