import { http } from "@/shared/lib";

export const deleteAdminUserApi = (id: string) =>
  http.delete(`/api/admin-users/${id}`);
