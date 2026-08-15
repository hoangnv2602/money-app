import { http } from "@/shared/lib";
import type { AdminUserDto, UpdateAdminUserRequest } from "../types";

export const updateAdminUserApi = (id: string, data: UpdateAdminUserRequest) =>
  http.put<AdminUserDto>(`/api/admin-users/${id}`, data);
