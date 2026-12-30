"use client";

import { useQuery } from "@tanstack/react-query";
import { permissionsApi, GetPermissionsParams } from "@/modules/permissions/api";

export function usePermissions(params?: GetPermissionsParams) {
  return useQuery({
    queryKey: ["permissions", params],
    queryFn: () => permissionsApi.getAll(params),
  });
}
