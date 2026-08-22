import { http, withQuery } from "@/shared/lib";
import type { PermissionDto } from "../types";

export interface GetPermissionsParams {
  page?: number;
  pageSize?: number;
  search?: string;
  module?: string;
}

/**
 * Chỉ đọc. Quyền do lập trình viên khai trong `PermissionDefinitions` bên api/ và
 * seeder ghi vào DB — API không có endpoint tạo/sửa/xoá quyền.
 */
export const permissionsApi = {
  getAll: (params?: GetPermissionsParams) =>
    http.getPaged<PermissionDto>(withQuery("/api/permissions", params)),
  getById: (id: string) => http.get<PermissionDto>(`/api/permissions/${id}`),
};
