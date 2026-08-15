import type { RoleDto } from "../types";

/**
 * RoleService - handles role business logic
 */
class RoleService {
  /**
   * Get role status badge color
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

  /**
   * Get permission count
   */
  getPermissionCount(role: RoleDto): number {
    return role.permissions?.length || 0;
  }

  /**
   * Format permissions for display
   */
  formatPermissions(role: RoleDto): string {
    const count = this.getPermissionCount(role);
    return count === 0 ? "No permissions" : `${count} permission${count > 1 ? "s" : ""}`;
  }
}

export const roleService = new RoleService();
