import { http } from "@/shared/lib";
import type { RoleDto, CreateRoleRequest } from "../types";

export const createRoleApi = (data: CreateRoleRequest) =>
  http.post<RoleDto>("/api/roles", data);
