import { http } from "@/shared/lib";
import type { RoleDto, UpdateRoleRequest } from "../types";

export const updateRoleApi = (id: string, data: UpdateRoleRequest) =>
  http.put<RoleDto>(`/api/roles/${id}`, data);
