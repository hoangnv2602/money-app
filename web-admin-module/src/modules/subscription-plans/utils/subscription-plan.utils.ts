import type { SubscriptionPlanDto } from "../types";

/**
 * Check if subscription plan is active
 */
export function isActivePlan(plan: SubscriptionPlanDto): boolean {
  return plan.isActive;
}

/**
 * Check if subscription plan is default
 */
export function isDefaultPlan(plan: SubscriptionPlanDto): boolean {
  return plan.isDefault;
}

/**
 * Format plan features as list
 */
export function formatFeatures(features?: string[]): string {
  if (!features || features.length === 0) return "-";
  return features.join(", ");
}

/**
 * Calculate price per day
 */
export function getPricePerDay(plan: SubscriptionPlanDto): number {
  if (!plan.durationDays) return 0;
  return Math.round(plan.price / plan.durationDays);
}