import { http, withQuery } from "@/shared/lib";
import type { CreateRoleRequest, RoleDto, UpdateRoleRequest } from "../types";

export interface GetRolesParams {
  page?: number;
  pageSize?: number;
  search?: string;
  isActive?: string;
}

export const rolesApi = {
  getAll: (params?: GetRolesParams) =>
    http.getPaged<RoleDto>(withQuery("/api/roles", params)),
  getById: (id: string) => http.get<RoleDto>(`/api/roles/${id}`),
  create: (data: CreateRoleRequest) => http.post<RoleDto>("/api/roles", data),
  update: (id: string, data: UpdateRoleRequest) =>
    http.put<RoleDto>(`/api/roles/${id}`, data),
  delete: (id: string) => http.delete(`/api/roles/${id}`),
};
