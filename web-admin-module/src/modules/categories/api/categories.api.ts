import { http } from "@/shared/lib";
import type { Category } from "@/modules/categories/types";

export const categoriesApi = {
  getAll: (params?: { page?: number; pageSize?: number; search?: string }) => {
    const searchParams = new URLSearchParams();
    if (params?.page) searchParams.set("page", params.page.toString());
    if (params?.pageSize) searchParams.set("pageSize", params.pageSize.toString());
    if (params?.search) searchParams.set("search", params.search);
    const query = searchParams.toString();
    return http.get<{ items: Category[]; total: number }>(`/api/categories${query ? `?${query}` : ""}`);
  },
  getById: (id: string) => http.get<Category>(`/api/categories/${id}`),
  create: (data: unknown) => http.post<Category>("/api/categories", data),
  update: (id: string, data: unknown) => http.put<Category>(`/api/categories/${id}`, data),
  delete: (id: string) => http.delete(`/api/categories/${id}`),
};