import { http } from "@/shared/lib";

export const deletePermissionApi = (id: string) =>
  http.delete(`/api/permissions/${id}`);
