// Auth types for authentication
export interface LoginPayload {
  email: string;
  password: string;
}

export interface LoginResponse {
  accessToken: string;
  refreshToken: string;
  expiresAt: string;
  admin?: AdminDto | null;
  customer?: CustomerDto | null;
}

export interface AdminDto {
  id: string;
  email: string;
  fullName: string;
  phoneNumber?: string;
  avatarUrl?: string;
  roleName: string;
  roleId?: string;
  isAllAccess: boolean;
  permissions: string[];
}

export interface CustomerDto {
  id: string;
  email: string;
  fullName: string;
  phoneNumber?: string;
  avatarUrl?: string;
  emailVerified: boolean;
}

// User type derived from API response
export interface User {
  id: string;
  email: string;
  fullName: string;
  phoneNumber?: string;
  roleId?: string;
  roleName?: string;
  isAllAccess?: boolean;
  permissions?: string[];
  isActive: boolean;
  lastLoginAt?: string;
  createdAt: string;
  updatedAt?: string;
}
