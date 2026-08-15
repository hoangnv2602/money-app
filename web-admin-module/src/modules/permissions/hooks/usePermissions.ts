"use client";

import { useQuery } from "@tanstack/react-query";
import { getPermissionsApi } from "@/modules/permissions/api";

export function usePermissions() {
  return useQuery({
    queryKey: ["permissions"],
    queryFn: getPermissionsApi,
  });
}
