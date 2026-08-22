import { http, withQuery } from "@/shared/lib";
import type {
  AdminUserDto,
  CreateAdminUserRequest,
  UpdateAdminUserRequest,
} from "../types";

export interface GetAdminUsersParams {
  page?: number;
  pageSize?: number;
  search?: string;
  status?: string;
}

export const adminUsersApi = {
  getAll: (params?: GetAdminUsersParams) =>
    http.getPaged<AdminUserDto>(withQuery("/api/admin-users", params)),
  getById: (id: string) => http.get<AdminUserDto>(`/api/admin-users/${id}`),
  create: (data: CreateAdminUserRequest) =>
    http.post<AdminUserDto>("/api/admin-users", data),
  update: (id: string, data: UpdateAdminUserRequest) =>
    http.put<AdminUserDto>(`/api/admin-users/${id}`, data),
  delete: (id: string) => http.delete(`/api/admin-users/${id}`),
};
