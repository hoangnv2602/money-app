"use client";

import { useState, useCallback } from "react";
import { useDebounce } from "@/shared/hooks";
import { useAdminUsers, useCreateAdminUser, useUpdateAdminUser, useDeleteAdminUser } from "@/modules/admin-users/hooks";
import { useRoles } from "@/modules/roles";
import { AdminUserTable, AdminUserDialog } from "@/modules/admin-users/components";
import type { AdminUserDto } from "@/modules/admin-users/types";
import type { AdminUserFormData } from "@/modules/admin-users/schemas";
import {
  AlertDialog,
  AlertDialogAction,
  AlertDialogCancel,
  AlertDialogContent,
  AlertDialogDescription,
  AlertDialogFooter,
  AlertDialogHeader,
  AlertDialogTitle,
} from "@/shared/ui/alert-dialog";

export function AdminUsersPage() {
  const [page, setPage] = useState(1);
  const [pageSize, setPageSize] = useState(10);
  const [search, setSearch] = useState("");
  const debouncedSearch = useDebounce(search, 300);
  const [filterValues, setFilterValues] = useState<Record<string, string>>({});
  const [dialogOpen, setDialogOpen] = useState(false);
  const [deleteDialogOpen, setDeleteDialogOpen] = useState(false);
  const [selectedUser, setSelectedUser] = useState<AdminUserDto | null>(null);

  const { data, isLoading, error } = useAdminUsers({ page, pageSize, search: debouncedSearch, status: filterValues.status });
  const { data: rolesData } = useRoles({ pageSize: 100 });
  const createUser = useCreateAdminUser();
  const updateUser = useUpdateAdminUser();
  const deleteUser = useDeleteAdminUser();

  const handleAddNew = () => {
    setSelectedUser(null);
    setDialogOpen(true);
  };

  const handleEdit = (user: AdminUserDto) => {
    setSelectedUser(user);
    setDialogOpen(true);
  };

  const handleDelete = (user: AdminUserDto) => {
    setSelectedUser(user);
    setDeleteDialogOpen(true);
  };

  const handleSubmit = (formData: AdminUserFormData) => {
    if (selectedUser) {
      // password rỗng nghĩa là giữ mật khẩu cũ — service bên api/ xử lý đúng như vậy.
      updateUser.mutate(
        { id: selectedUser.id, data: formData },
        { onSuccess: () => setDialogOpen(false) }
      );
    } else {
      createUser.mutate(
        { ...formData, roleId: formData.roleId ?? "" },
        { onSuccess: () => setDialogOpen(false) }
      );
    }
  };

  const handleConfirmDelete = () => {
    if (selectedUser) {
      deleteUser.mutate(selectedUser.id, {
        onSuccess: () => setDeleteDialogOpen(false),
      });
    }
  };

  const handleSearch = useCallback((searchValue: string) => {
    setSearch(searchValue);
    setPage(1);
  }, []);

  const handlePageChange = useCallback((newPage: number) => {
    setPage(newPage);
  }, []);

  const handleFilterChange = useCallback((key: string, value: string) => {
    setFilterValues((prev) => ({ ...prev, [key]: value }));
    setPage(1);
  }, []);

  const roles = rolesData?.items ?? [];

  if (error) {
    return (
      <div className="flex items-center justify-center h-64 text-destructive">
        Failed to load admin users: {error.message}
      </div>
    );
  }

  return (
    <div className="space-y-4">
      <div>
        <h1 className="text-2xl font-semibold">Admin User Management</h1>
        <p className="text-sm text-muted-foreground mt-0.5">
          Manage system administrators and their access
        </p>
      </div>

      <AdminUserTable
        users={data?.items || []}
        total={data?.total || 0}
        page={page}
        pageSize={pageSize}
        onPageSizeChange={setPageSize}
        isLoading={isLoading}
        onEdit={handleEdit}
        onDelete={handleDelete}
        onAddNew={handleAddNew}
        onPageChange={handlePageChange}
        onSearch={handleSearch}
        filters={[
          {
            key: "status",
            label: "Status",
            type: "select",
            options: [
              { label: "All", value: "all" },
              { label: "Active", value: "active" },
              { label: "Inactive", value: "inactive" },
            ],
            placeholder: "All statuses",
          },
        ]}
        filterValues={filterValues}
        onFilterChange={handleFilterChange}
      />

      <AdminUserDialog
        open={dialogOpen}
        onOpenChange={setDialogOpen}
        user={selectedUser}
        roles={roles}
        onSubmit={handleSubmit}
        isPending={createUser.isPending || updateUser.isPending}
      />

      <AlertDialog open={deleteDialogOpen} onOpenChange={setDeleteDialogOpen}>
        <AlertDialogContent>
          <AlertDialogHeader>
            <AlertDialogTitle>Delete Admin User</AlertDialogTitle>
            <AlertDialogDescription>
              Are you sure you want to delete the admin user &quot;{selectedUser?.fullName}&quot;?
              This action cannot be undone.
            </AlertDialogDescription>
          </AlertDialogHeader>
          <AlertDialogFooter>
            <AlertDialogCancel>Cancel</AlertDialogCancel>
            <AlertDialogAction
              onClick={handleConfirmDelete}
              className="bg-destructive text-destructive-foreground hover:bg-destructive/90"
            >
              Delete
            </AlertDialogAction>
          </AlertDialogFooter>
        </AlertDialogContent>
      </AlertDialog>
    </div>
  );
}
