import type { RoleDto } from "../types";

/**
 * Check if role has a specific permission
 */
export function hasPermission(role: RoleDto | null, permissionName: string): boolean {
  if (!role?.permissions) return false;
  return role.permissions.some((p) => p.name === permissionName);
}

/**
 * Check if role has all specified permissions
 */
export function hasAllPermissions(role: RoleDto | null, permissionNames: string[]): boolean {
  if (!role?.permissions) return false;
  return permissionNames.every((name) =>
    role.permissions.some((p) => p.name === name)
  );
}
