"use client";

import { useQuery } from "@tanstack/react-query";
import { getRoleByIdApi } from "@/modules/roles/api";

export function useRole(id: string | undefined) {
  return useQuery({
    queryKey: ["roles", id],
    queryFn: () => getRoleByIdApi(id!),
    enabled: !!id,
  });
}
