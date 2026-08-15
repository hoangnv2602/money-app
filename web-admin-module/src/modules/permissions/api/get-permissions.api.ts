import { http } from "@/shared/lib";
import type { PermissionDto } from "../types";

export const getPermissionsApi = () =>
  http.get<PermissionDto[]>("/api/permissions");

export const getPermissionByIdApi = (id: string) =>
  http.get<PermissionDto>(`/api/permissions/${id}`);
