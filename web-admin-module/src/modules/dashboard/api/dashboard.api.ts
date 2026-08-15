import { http } from "@/shared/lib";
import type { DashboardStats } from "@/modules/dashboard/types";

export const dashboardApi = {
  getStats: () => http.get<DashboardStats>("/api/dashboard/stats"),
};
