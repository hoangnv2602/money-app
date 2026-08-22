"use client";

import { useQuery } from "@tanstack/react-query";
import { rolesApi } from "@/modules/roles/api";

export function useRole(id: string | undefined) {
  return useQuery({
    queryKey: ["roles", id],
    queryFn: () => rolesApi.getById(id!),
    enabled: !!id,
  });
}
