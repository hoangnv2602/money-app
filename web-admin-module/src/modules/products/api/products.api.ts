import { http } from "@/shared/lib";
import type { Product } from "@/modules/products/types";

export const productsApi = {
  getAll: (params?: { page?: number; pageSize?: number; search?: string }) => {
    const searchParams = new URLSearchParams();
    if (params?.page) searchParams.set("page", params.page.toString());
    if (params?.pageSize) searchParams.set("pageSize", params.pageSize.toString());
    if (params?.search) searchParams.set("search", params.search);
    const query = searchParams.toString();
    return http.get<{ items: Product[]; total: number }>(`/api/products${query ? `?${query}` : ""}`);
  },
  getById: (id: string) => http.get<Product>(`/api/products/${id}`),
  create: (data: unknown) => http.post<Product>("/api/products", data),
  update: (id: string, data: unknown) => http.put<Product>(`/api/products/${id}`, data),
  delete: (id: string) => http.delete(`/api/products/${id}`),
};