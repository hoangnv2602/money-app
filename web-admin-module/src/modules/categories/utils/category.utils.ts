import type { Category } from "../types";

/**
 * Check if category is income type
 */
export function isIncomeCategory(category: Category): boolean {
  return category.transactionType === 1;
}

/**
 * Check if category is expense type
 */
export function isExpenseCategory(category: Category): boolean {
  return category.transactionType === 2;
}

/**
 * Format transaction type for display
 */
export function formatTransactionType(transactionType?: number): string {
  switch (transactionType) {
    case 1:
      return "Income";
    case 2:
      return "Expense";
    default:
      return "-";
  }
}