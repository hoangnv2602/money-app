import type { Book } from "../types";

/**
 * BookService - handles book business logic
 */
class BookService {
  /**
   * Format price for display
   */
  formatPrice(price?: number): string {
    if (price === undefined || price === null) return "-";
    return new Intl.NumberFormat("vi-VN", {
      style: "currency",
      currency: "VND",
    }).format(price);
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

export const bookService = new BookService();