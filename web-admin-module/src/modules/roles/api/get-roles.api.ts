import { http } from "@/shared/lib";
import type { RoleDto } from "../types";

export const getRolesApi = () =>
  http.get<RoleDto[]>("/api/roles");

export const getRoleByIdApi = (id: string) =>
  http.get<RoleDto>(`/api/roles/${id}`);
