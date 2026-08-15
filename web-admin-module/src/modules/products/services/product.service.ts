import type { Product } from "../types";

/**
 * ProductService - handles product business logic
 */
class ProductService {
  /**
   * Get status badge color
   */
  getStatusColor(isActive: boolean): string {
    return isActive
      ? "bg-green-100 text-green-800"
      : "bg-red-100 text-red-800";
  }

  /**
   * Get status label
   */
  getStatusLabel(isActive: boolean): string {
    return isActive ? "Active" : "Inactive";
  }
}

export const productService = new ProductService();