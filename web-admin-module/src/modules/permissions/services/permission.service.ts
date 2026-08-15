import type { PermissionDto } from "../types";

/**
 * PermissionService - handles permission business logic
 */
class PermissionService {
  /**
   * Format permission for display
   */
  formatPermission(permission: PermissionDto): string {
    const actions = [];
    if (permission.canView) actions.push("View");
    if (permission.canCreate) actions.push("Create");
    if (permission.canUpdate) actions.push("Update");
    if (permission.canDelete) actions.push("Delete");
    return `${permission.name} (${actions.join(", ")})`;
  }

  /**
   * Get permission badge color based on module
   */
  getModuleColor(module: string): string {
    const colors: Record<string, string> = {
      users: "bg-blue-100 text-blue-800",
      roles: "bg-purple-100 text-purple-800",
      categories: "bg-green-100 text-green-800",
      books: "bg-yellow-100 text-yellow-800",
      subscriptions: "bg-pink-100 text-pink-800",
      settings: "bg-gray-100 text-gray-800",
    };
    return colors[module.toLowerCase()] || "bg-gray-100 text-gray-800";
  }
}

export const permissionService = new PermissionService();
