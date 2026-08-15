import type { AdminUserDto } from "../types";

/**
 * AdminUserService - handles admin user business logic
 */
class AdminUserService {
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

  /**
   * Format last login time
   */
  formatLastLogin(lastLoginAt?: string): string {
    if (!lastLoginAt) return "Never";
    const date = new Date(lastLoginAt);
    const now = new Date();
    const diff = now.getTime() - date.getTime();
    const minutes = Math.floor(diff / 60000);
    const hours = Math.floor(diff / 3600000);
    const days = Math.floor(diff / 86400000);

    if (minutes < 1) return "Just now";
    if (minutes < 60) return `${minutes}m ago`;
    if (hours < 24) return `${hours}h ago`;
    if (days < 7) return `${days}d ago`;
    return date.toLocaleDateString();
  }

  /**
   * Check if user is recently active (within 7 days)
   */
  isRecentlyActive(admin: AdminUserDto): boolean {
    if (!admin.lastLoginAt) return false;
    const lastLogin = new Date(admin.lastLoginAt);
    const now = new Date();
    const diff = now.getTime() - lastLogin.getTime();
    return diff < 7 * 24 * 60 * 60 * 1000;
  }
}

export const adminUserService = new AdminUserService();
