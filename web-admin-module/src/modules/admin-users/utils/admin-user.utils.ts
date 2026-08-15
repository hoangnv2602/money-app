import type { AdminUserDto } from "../types";

/**
 * Check if admin user is super admin (has all permissions)
 */
export function isSuperAdmin(user: AdminUserDto | null): boolean {
  if (!user?.roleName) return false;
  return user.roleName.toLowerCase() === "super admin";
}

/**
 * Mask email for privacy
 */
export function maskEmail(email: string): string {
  const [name, domain] = email.split("@");
  if (name.length <= 2) return email;
  const masked = name[0] + "*".repeat(name.length - 2) + name[name.length - 1];
  return `${masked}@${domain}`;
}

/**
 * Format phone number for display
 */
export function formatPhoneNumber(phone?: string): string {
  if (!phone) return "-";
  return phone;
}
