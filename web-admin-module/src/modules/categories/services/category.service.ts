import type { Category } from "../types";

/**
 * CategoryService - handles category business logic
 */
class CategoryService {
  /**
   * Get transaction type label
   */
  getTransactionTypeLabel(transactionType?: number): string {
    switch (transactionType) {
      case 1:
        return "Income";
      case 2:
        return "Expense";
      default:
        return "Both";
    }
  }

  /**
   * Get status badge color
   */
  getStatusColor(isActive?: boolean): string {
    return isActive
      ? "bg-green-100 text-green-800"
      : "bg-red-100 text-red-800";
  }

  /**
   * Get status label
   */
  getStatusLabel(isActive?: boolean): string {
    return isActive ? "Active" : "Inactive";
  }
}

export const categoryService = new CategoryService();