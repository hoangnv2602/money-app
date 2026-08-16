"use client";

import { useQuery } from "@tanstack/react-query";
import { getRolesApi, type GetRolesParams } from "@/modules/roles/api";

export function useRoles(params?: GetRolesParams) {
  return useQuery({
    queryKey: ["roles", params],
    queryFn: () => getRolesApi(params),
  });
}
