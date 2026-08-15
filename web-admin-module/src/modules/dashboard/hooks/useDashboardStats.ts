"use client";

import { useQuery } from "@tanstack/react-query";
import { dashboardApi } from "@/modules/dashboard/api";

export function useDashboardStats() {
  return useQuery({
    queryKey: ["dashboard", "stats"],
    queryFn: () => dashboardApi.getStats(),
  });
}
