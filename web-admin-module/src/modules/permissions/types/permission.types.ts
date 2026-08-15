export interface PermissionDto {
  id: string;
  name: string;
  description?: string;
  module: string;
  canView: boolean;
  canCreate: boolean;
  canUpdate: boolean;
  canDelete: boolean;
  createdAt: string;
}

export interface CreatePermissionRequest {
  name: string;
  description?: string;
  module: string;
  canView?: boolean;
  canCreate?: boolean;
  canUpdate?: boolean;
  canDelete?: boolean;
}

export interface UpdatePermissionRequest {
  name?: string;
  description?: string;
  module?: string;
  canView?: boolean;
  canCreate?: boolean;
  canUpdate?: boolean;
  canDelete?: boolean;
}
