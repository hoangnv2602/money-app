import { http } from "@/shared/lib";
import type { SubscriptionPlanDto } from "@/modules/subscription-plans/types";

export const subscriptionPlansApi = {
  getAll: () => http.get<SubscriptionPlanDto[]>("/api/subscriptions/plans"),
  getActive: () => http.get<SubscriptionPlanDto[]>("/api/subscriptions/plans/active"),
  getById: (id: string) => http.get<SubscriptionPlanDto>(`/api/subscriptions/plans/${id}`),
  create: (data: unknown) => http.post<SubscriptionPlanDto>("/api/subscriptions/plans", data),
  update: (id: string, data: unknown) => http.put<SubscriptionPlanDto>(`/api/subscriptions/plans/${id}`, data),
  delete: (id: string) => http.delete(`/api/subscriptions/plans/${id}`),
};