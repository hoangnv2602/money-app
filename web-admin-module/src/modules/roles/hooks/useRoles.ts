"use client";

import { useQuery } from "@tanstack/react-query";
import { getRolesApi } from "@/modules/roles/api";

export function useRoles() {
  return useQuery({
    queryKey: ["roles"],
    queryFn: getRolesApi,
  });
}
