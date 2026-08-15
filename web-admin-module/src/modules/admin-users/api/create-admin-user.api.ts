import { http } from "@/shared/lib";
import type { AdminUserDto, CreateAdminUserRequest } from "../types";

export const createAdminUserApi = (data: CreateAdminUserRequest) =>
  http.post<AdminUserDto>("/api/admin-users", data);
