import { http } from "@/shared/lib";
import type { PermissionDto } from "../types";

export interface GetPermissionsParams {
  page?: number;
  pageSize?: number;
  search?: string;
  module?: string;
}

export const getPermissionsApi = (params?: GetPermissionsParams) => {
  const searchParams = new URLSearchParams();
  if (params?.page) searchParams.set("page", params.page.toString());
  if (params?.pageSize) searchParams.set("pageSize", params.pageSize.toString());
  if (params?.search) searchParams.set("search", params.search);
  if (params?.module && params.module !== "all") searchParams.set("module", params.module);

  const query = searchParams.toString();
  return http.getPaged<PermissionDto>(`/api/permissions${query ? `?${query}` : ""}`);
};

export const getPermissionByIdApi = (id: string) =>
  http.get<PermissionDto>(`/api/permissions/${id}`);
