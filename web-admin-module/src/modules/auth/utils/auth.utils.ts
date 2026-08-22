import type { LoginResponse, User } from "../types/auth.types";

/**
 * Get user initials from full name
 */
export function getUserInitials(name: string): string {
  return name
    .split(" ")
    .map((n) => n[0])
    .join("")
    .toUpperCase()
    .slice(0, 2);
}

/**
 * Generate avatar URL from user name using dicebear
 */
export function getAvatarUrl(name: string): string {
  return `https://api.dicebear.com/7.x/initials/svg?seed=${encodeURIComponent(name)}`;
}

/**
 * Check if user has a specific role
 */
export function hasRole(user: User | null, roleName: string): boolean {
  return user?.roleName === roleName;
}

/**
 * Đưa người đăng nhập về một kiểu `User` duy nhất.
 *
 * `/api/auth/login` trả `admin` hoặc `customer` tuỳ loại tài khoản, và trang quản trị
 * chỉ quan tâm tới hình dạng chung — ưu tiên `admin` vì đó là tài khoản của trang này.
 */
export function userFromLoginResponse(response: LoginResponse): User | null {
  if (response.admin) {
    const admin = response.admin;
    return {
      id: admin.id,
      email: admin.email,
      fullName: admin.fullName,
      phoneNumber: admin.phoneNumber,
      roleId: admin.roleId,
      roleName: admin.roleName,
      isActive: true,
      createdAt: new Date().toISOString(),
    };
  }

  if (response.customer) {
    const customer = response.customer;
    return {
      id: customer.id,
      email: customer.email,
      fullName: customer.fullName,
      phoneNumber: customer.phoneNumber,
      isActive: true,
      createdAt: new Date().toISOString(),
    };
  }

  return null;
}
