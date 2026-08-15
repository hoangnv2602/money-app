import { http } from "@/shared/lib";
import type { Book } from "@/modules/books/types";

export const booksApi = {
  getAll: (params?: { page?: number; pageSize?: number; search?: string }) => {
    const searchParams = new URLSearchParams();
    if (params?.page) searchParams.set("page", params.page.toString());
    if (params?.pageSize) searchParams.set("pageSize", params.pageSize.toString());
    if (params?.search) searchParams.set("search", params.search);
    const query = searchParams.toString();
    return http.get<{ items: Book[]; total: number }>(`/api/books${query ? `?${query}` : ""}`);
  },
  getById: (id: string) => http.get<Book>(`/api/books/${id}`),
  create: (data: unknown) => http.post<Book>("/api/books", data),
  update: (id: string, data: unknown) => http.put<Book>(`/api/books/${id}`, data),
  delete: (id: string) => http.delete(`/api/books/${id}`),
};