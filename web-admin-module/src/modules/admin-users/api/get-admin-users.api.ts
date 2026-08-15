import { http } from "@/shared/lib";
import type { AdminUserDto, PaginatedResult } from "../types";

export interface GetAdminUsersParams {
  page?: number;
  pageSize?: number;
  search?: string;
  status?: string;
}

export const getAdminUsersApi = (params?: GetAdminUsersParams) => {
  const searchParams = new URLSearchParams();
  if (params?.page) searchParams.set("page", params.page.toString());
  if (params?.pageSize) searchParams.set("pageSize", params.pageSize.toString());
  if (params?.search) searchParams.set("search", params.search);
  if (params?.status) searchParams.set("status", params.status);

  const query = searchParams.toString();
  return http.get<PaginatedResult<AdminUserDto>>(
    `/api/admin-users${query ? `?${query}` : ""}`
  );
};

export const getAdminUserByIdApi = (id: string) =>
  http.get<AdminUserDto>(`/api/admin-users/${id}`);
