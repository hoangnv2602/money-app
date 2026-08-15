import { http } from "@/shared/lib";

export const deleteRoleApi = (id: string) =>
  http.delete(`/api/roles/${id}`);
