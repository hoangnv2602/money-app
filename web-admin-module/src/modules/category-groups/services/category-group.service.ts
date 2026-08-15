import type { CategoryGroup } from "../types";

/**
 * CategoryGroupService - handles category group business logic
 */
class CategoryGroupService {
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

  /**
   * Get category count label
   */
  getCategoryCount(group: CategoryGroup): string {
    const count = group.categories?.length || 0;
    return count === 1 ? "1 category" : `${count} categories`;
  }
}

export const categoryGroupService = new CategoryGroupService();