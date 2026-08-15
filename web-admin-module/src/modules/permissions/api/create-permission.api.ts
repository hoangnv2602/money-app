import { http } from "@/shared/lib";
import type { PermissionDto, CreatePermissionRequest } from "../types";

export const createPermissionApi = (data: CreatePermissionRequest) =>
  http.post<PermissionDto>("/api/permissions", data);
