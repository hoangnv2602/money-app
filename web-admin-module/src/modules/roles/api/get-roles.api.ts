import { http } from "@/shared/lib";
import type { RoleDto } from "../types";

export interface GetRolesParams {
  page?: number;
  pageSize?: number;
  search?: string;
  isActive?: string;
}

export const getRolesApi = (params?: GetRolesParams) => {
  const searchParams = new URLSearchParams();
  if (params?.page) searchParams.set("page", params.page.toString());
  if (params?.pageSize) searchParams.set("pageSize", params.pageSize.toString());
  if (params?.search) searchParams.set("search", params.search);
  if (params?.isActive) searchParams.set("isActive", params.isActive);

  const query = searchParams.toString();
  return http.getPaged<RoleDto>(`/api/roles${query ? `?${query}` : ""}`);
};

export const getRoleByIdApi = (id: string) =>
  http.get<RoleDto>(`/api/roles/${id}`);
