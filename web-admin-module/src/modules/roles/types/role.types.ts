export interface RolePermissionDto {
  id: string;
  name: string;
  module: string;
}

/** Khớp `RoleDto` bên api/src/DDD.Application.Contracts/Roles/. */
export interface RoleDto {
  id: string;
  name: string;
  description?: string;

  /** `"All"` (toàn quyền) hoặc `"Custom"` (theo permission được gán). */
  type: RoleType;

  /** Tiện ích do API suy ra từ `type`. */
  isAllAccess: boolean;

  isActive: boolean;
  permissions: RolePermissionDto[];
  createdAt: string;
  updatedAt?: string;
}

export type RoleType = "All" | "Custom";

export interface CreateRoleRequest {
  name: string;
  description?: string;
  type: RoleType;
  permissionIds: string[];
}

export interface UpdateRoleRequest {
  name?: string;
  description?: string;
  type?: RoleType;
  permissionIds?: string[];
}
