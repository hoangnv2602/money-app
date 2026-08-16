"use client";

import { useQuery } from "@tanstack/react-query";
import { getPermissionsApi, type GetPermissionsParams } from "@/modules/permissions/api";

export function usePermissions(params?: GetPermissionsParams) {
  return useQuery({
    queryKey: ["permissions", params],
    queryFn: () => getPermissionsApi(params),
  });
}
