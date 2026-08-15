import type { AdminDto, LoginResponse, User } from "../types/auth.types";

/**
 * AuthService - handles authentication business logic
 * Service layer is independent from React (no hooks, no JSX)
 */
class AuthService {
  /**
   * Map AdminDto to User type
   */
  mapAdminToUser(admin: AdminDto): User {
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

  /**
   * Get token from LoginResponse
   */
  getToken(response: LoginResponse): string {
    return response.accessToken;
  }

  /**
   * Get user from LoginResponse (prefer admin over customer)
   */
  getUser(response: LoginResponse): User | null {
    if (response.admin) {
      return this.mapAdminToUser(response.admin);
    }
    if (response.customer) {
      return {
        id: response.customer.id,
        email: response.customer.email,
        fullName: response.customer.fullName,
        phoneNumber: response.customer.phoneNumber,
        isActive: true,
        createdAt: new Date().toISOString(),
      };
    }
    return null;
  }
}

// Singleton export
export const authService = new AuthService();
