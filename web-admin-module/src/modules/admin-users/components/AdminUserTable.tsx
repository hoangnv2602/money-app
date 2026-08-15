"use client";

import { useState, useCallback, useEffect, useRef } from "react";
import { Pencil, Trash2, Plus, User } from "lucide-react";
import type { AdminUserDto } from "@/modules/admin-users/types";
import type { RoleDto } from "@/modules/roles/types";
import { adminUserService } from "@/modules/admin-users/services";
import { Button } from "@/shared/ui/button";
import { DataTable, Column, FilterConfig, SortDirection } from "@/shared/components/DataTable";

interface AdminUserTableProps {
  users: AdminUserDto[];
  total: number;
  page: number;
  pageSize: number;
  isLoading: boolean;
  onEdit: (user: AdminUserDto) => void;
  onDelete: (user: AdminUserDto) => void;
  onAddNew: () => void;
  onPageChange: (page: number) => void;
  onPageSizeChange?: (pageSize: number) => void;
  onSearch: (search: string) => void;
  filters?: FilterConfig[];
  filterValues?: Record<string, string>;
  onFilterChange?: (key: string, value: string) => void;
  sortKey?: string;
  sortDirection?: SortDirection;
  onSortChange?: (key: string, direction: SortDirection) => void;
  roles?: RoleDto[];
}

export function AdminUserTable({
  users,
  total,
  page,
  pageSize,
  isLoading,
  onEdit,
  onDelete,
  onAddNew,
  onPageChange,
  onPageSizeChange,
  onSearch,
  filters = [],
  filterValues = {},
  onFilterChange,
  sortKey,
  sortDirection,
  onSortChange,
  roles = [],
}: AdminUserTableProps) {
  const [searchValue, setSearchValue] = useState("");
  const debounceTimerRef = useRef<NodeJS.Timeout | null>(null);

  // Debounced search
  useEffect(() => {
    if (debounceTimerRef.current) {
      clearTimeout(debounceTimerRef.current);
    }
    debounceTimerRef.current = setTimeout(() => {
      onSearch(searchValue);
    }, 300);

    return () => {
      if (debounceTimerRef.current) {
        clearTimeout(debounceTimerRef.current);
      }
    };
  }, [searchValue, onSearch]);

  const columns: Column<AdminUserDto>[] = [
    {
      key: "fullName",
      header: "User",
      sortable: true,
      render: (user) => (
        <div className="flex items-center gap-3">
          <div className="flex h-9 w-9 items-center justify-center rounded-full bg-muted">
            <User className="h-4 w-4 text-muted-foreground" />
          </div>
          <span className="font-medium">{user.fullName}</span>
        </div>
      ),
    },
    {
      key: "email",
      header: "Email",
      sortable: true,
      render: (user) => (
        <span className="text-sm text-muted-foreground">{user.email}</span>
      ),
    },
    {
      key: "roleName",
      header: "Role",
      sortable: true,
      render: (user) =>
        user.roleName ? (
          <span className="inline-flex rounded bg-secondary px-2 py-0.5 text-xs">
            {user.roleName}
          </span>
        ) : (
          <span className="text-xs text-muted-foreground">No role</span>
        ),
    },
    {
      key: "isActive",
      header: "Status",
      sortable: true,
      render: (user) => (
        <span
          className={`inline-flex rounded-full px-2 py-1 text-xs font-medium ${
            user.isActive
              ? "bg-green-100 text-green-800"
              : "bg-red-100 text-red-800"
          }`}
        >
          {user.isActive ? "Active" : "Inactive"}
        </span>
      ),
    },
    {
      key: "lastLoginAt",
      header: "Last Login",
      sortable: true,
      render: (user) => (
        <span className="text-sm text-muted-foreground">
          {adminUserService.formatLastLogin(user.lastLoginAt)}
        </span>
      ),
    },
    {
      key: "actions",
      header: "Actions",
      className: "text-right w-[100px]",
      sortable: false,
      fixed: "right",
      render: (user) => (
        <div className="flex justify-end gap-1">
          <Button
            variant="ghost"
            size="icon-sm"
            onClick={() => onEdit(user)}
          >
            <Pencil className="h-4 w-4" />
          </Button>
          <Button
            variant="ghost"
            size="icon-sm"
            className="text-destructive hover:text-destructive"
            onClick={() => onDelete(user)}
          >
            <Trash2 className="h-4 w-4" />
          </Button>
        </div>
      ),
    },
  ];

  return (
    <div className="space-y-4">
      <div className="flex justify-end">
        <Button onClick={onAddNew} size="sm">
          <Plus className="h-4 w-4 mr-2" />
          Add Admin
        </Button>
      </div>

      <DataTable
        data={users}
        columns={columns}
        isLoading={isLoading}
        page={page}
        pageSize={pageSize}
        total={total}
        onPageChange={onPageChange}
        onPageSizeChange={onPageSizeChange}
        searchPlaceholder="Search by name or email..."
        onSearch={setSearchValue}
        searchValue={searchValue}
        emptyMessage="No admin users found"
        filters={filters}
        filterValues={filterValues}
        onFilterChange={onFilterChange}
        sortKey={sortKey}
        sortDirection={sortDirection}
        onSortChange={onSortChange}
      />
    </div>
  );
}
