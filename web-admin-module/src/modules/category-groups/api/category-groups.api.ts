import { http } from "@/shared/lib";
import type { CategoryGroup } from "@/modules/category-groups/types";

export const categoryGroupsApi = {
  getAll: (params?: { page?: number; pageSize?: number; search?: string }) => {
    const searchParams = new URLSearchParams();
    if (params?.page) searchParams.set("page", params.page.toString());
    if (params?.pageSize) searchParams.set("pageSize", params.pageSize.toString());
    if (params?.search) searchParams.set("search", params.search);
    const query = searchParams.toString();
    return http.get<{ items: CategoryGroup[]; total: number }>(`/api/category-groups${query ? `?${query}` : ""}`);
  },
  getById: (id: string) => http.get<CategoryGroup>(`/api/category-groups/${id}`),
  create: (data: unknown) => http.post<CategoryGroup>("/api/category-groups", data),
  update: (id: string, data: unknown) => http.put<CategoryGroup>(`/api/category-groups/${id}`, data),
  delete: (id: string) => http.delete(`/api/category-groups/${id}`),
};