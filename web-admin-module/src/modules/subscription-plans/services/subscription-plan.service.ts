import type { SubscriptionPlanDto } from "../types";

class SubscriptionPlanService {
  formatPrice(price: number): string {
    return new Intl.NumberFormat("vi-VN", {
      style: "currency",
      currency: "VND",
    }).format(price);
  }

  formatDuration(days: number): string {
    if (days === 30) return "Monthly";
    if (days === 365) return "Yearly";
    if (days === 7) return "Weekly";
    return `${days} days`;
  }

  getStatusColor(isActive: boolean): string {
    return isActive ? "bg-green-100 text-green-800" : "bg-red-100 text-red-800";
  }

  getStatusLabel(isActive: boolean): string {
    return isActive ? "Active" : "Inactive";
  }
}

export const subscriptionPlanService = new SubscriptionPlanService();