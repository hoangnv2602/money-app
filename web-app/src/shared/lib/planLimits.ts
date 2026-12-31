"use client"

import { useQuery } from "@tanstack/react-query"
import { http } from "./http"

export interface PlanLimits {
  isPremium: boolean
  /** Null là không giới hạn. Không tính ví người khác chia sẻ. */
  maxWallets: number | null
  canCreateExpenseCategory: boolean
}

export const usePlanLimits = () =>
  useQuery({ queryKey: ["plan-limits"], queryFn: () => http.get<PlanLimits>("/subscriptions/limits") })
