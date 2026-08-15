import { http } from "@/shared/lib";
import type { PermissionDto, UpdatePermissionRequest } from "../types";

export const updatePermissionApi = (id: string, data: UpdatePermissionRequest) =>
  http.put<PermissionDto>(`/api/permissions/${id}`, data);
