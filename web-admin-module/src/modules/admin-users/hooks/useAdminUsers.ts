"use client";

import { useQuery } from "@tanstack/react-query";
import { adminUsersApi, GetAdminUsersParams } from "@/modules/admin-users/api";

export function useAdminUsers(params?: GetAdminUsersParams) {
  return useQuery({
    queryKey: ["admin-users", params],
    queryFn: () => adminUsersApi.getAll(params),
  });
}
