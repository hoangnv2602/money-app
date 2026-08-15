import type { CategoryGroup } from "../types";

/**
 * Check if category group has categories
 */
export function hasCategories(group: CategoryGroup): boolean {
  return (group.categories?.length || 0) > 0;
}

/**
 * Get first few category names
 */
export function getCategoryNames(group: CategoryGroup, limit = 2): string {
  const cats = group.categories || [];
  if (cats.length === 0) return "-";
  const names = cats.slice(0, limit).map((c) => c.name);
  if (cats.length > limit) {
    return `${names.join(", ")} +${cats.length - limit}`;
  }
  return names.join(", ");
}