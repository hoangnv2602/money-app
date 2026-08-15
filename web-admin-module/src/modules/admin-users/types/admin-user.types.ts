export interface AdminUserDto {
  id: string;
  email: string;
  fullName: string;
  phoneNumber?: string;
  roleId?: string;
  roleName?: string;
  isActive: boolean;
  lastLoginAt?: string;
  createdAt: string;
  updatedAt?: string;
}

export interface CreateAdminUserRequest {
  email: string;
  password: string;
  fullName: string;
  phoneNumber?: string;
  roleId?: string;
}

export interface UpdateAdminUserRequest {
  email?: string;
  fullName?: string;
  phoneNumber?: string;
  roleId?: string;
  isActive?: boolean;
}

export interface PaginatedResult<T> {
  items: T[];
  total: number;
  page: number;
  pageSize: number;
}
