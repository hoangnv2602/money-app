"use client"

import { useState, useCallback } from "react"
import { useRoles, useCreateRole, useUpdateRole, useDeleteRole } from "@/modules/roles/hooks"
import { usePermissions } from "@/modules/permissions/hooks"
import { RoleTable, RoleDialog } from "@/modules/roles/components"
import type { RoleDto } from "@/modules/roles/types"
import type { CreateRoleFormData, UpdateRoleFormData } from "@/modules/roles/schemas"
import type { SortDirection } from "@/shared/components/DataTable"
import {
  AlertDialog,
  AlertDialogAction,
  AlertDialogCancel,
  AlertDialogContent,
  AlertDialogDescription,
  AlertDialogFooter,
  AlertDialogHeader,
  AlertDialogTitle,
} from "@/shared/ui/alert-dialog"

export function RolesPage() {
  const { data: roles = [], isLoading: isLoadingRoles, error: errorRoles } = useRoles()
  const { data: permissions = [] } = usePermissions()
  const createRole = useCreateRole()
  const updateRole = useUpdateRole()
  const deleteRole = useDeleteRole()

  const [page, setPage] = useState(1)
  const [pageSize, setPageSize] = useState(10)
  const [search, setSearch] = useState("")
  const [sortKey, setSortKey] = useState("")
  const [sortDirection, setSortDirection] = useState<SortDirection>(null)
  const [filterValues, setFilterValues] = useState<Record<string, string>>({
    isActive: "all",
  })

  const [dialogOpen, setDialogOpen] = useState(false)
  const [deleteDialogOpen, setDeleteDialogOpen] = useState(false)
  const [selectedRole, setSelectedRole] = useState<RoleDto | null>(null)

  const handleSearch = useCallback((value: string) => {
    setSearch(value)
    setPage(1)
  }, [])

  const handleSortChange = useCallback((key: string, direction: SortDirection) => {
    setSortKey(key)
    setSortDirection(direction)
  }, [])

  const handleAddNew = () => {
    setSelectedRole(null)
    setDialogOpen(true)
  }

  const handleEdit = (role: RoleDto) => {
    setSelectedRole(role)
    setDialogOpen(true)
  }

  const handleDelete = (role: RoleDto) => {
    setSelectedRole(role)
    setDeleteDialogOpen(true)
  }

  const handleSubmit = (data: CreateRoleFormData | UpdateRoleFormData) => {
    if (selectedRole) {
      updateRole.mutate(
        { id: selectedRole.id, data },
        { onSuccess: () => setDialogOpen(false) }
      )
    } else {
      createRole.mutate(data as CreateRoleFormData, {
        onSuccess: () => setDialogOpen(false),
      })
    }
  }

  const handleConfirmDelete = () => {
    if (selectedRole) {
      deleteRole.mutate(selectedRole.id, {
        onSuccess: () => setDeleteDialogOpen(false),
      })
    }
  }

  if (isLoadingRoles) {
    return (
      <div className="flex items-center justify-center h-64">
        <div className="animate-spin rounded-full h-8 w-8 border-b-2 border-primary" />
      </div>
    )
  }

  if (errorRoles) {
    return (
      <div className="flex items-center justify-center h-64 text-destructive">
        Failed to load roles: {errorRoles.message}
      </div>
    )
  }

  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-2xl font-semibold">Role Management</h1>
        <p className="text-sm text-muted-foreground mt-0.5">
          Manage system roles and their permissions
        </p>
      </div>

      <RoleTable
        roles={roles}
        total={roles.length}
        page={page}
        pageSize={pageSize}
        isLoading={isLoadingRoles}
        onEdit={handleEdit}
        onDelete={handleDelete}
        onAddNew={handleAddNew}
        onPageChange={setPage}
        onPageSizeChange={setPageSize}
        onSearch={handleSearch}
        searchValue={search}
        sortKey={sortKey}
        sortDirection={sortDirection}
        onSortChange={handleSortChange}
        filters={[
          {
            key: "isActive",
            label: "Status",
            type: "select",
            options: [
              { label: "All", value: "all" },
              { label: "Active", value: "true" },
              { label: "Inactive", value: "false" },
            ],
          },
        ]}
        filterValues={filterValues}
        onFilterChange={(key, value) => setFilterValues((prev) => ({ ...prev, [key]: value }))}
      />

      <RoleDialog
        open={dialogOpen}
        onOpenChange={setDialogOpen}
        role={selectedRole}
        permissions={permissions}
        onSubmit={handleSubmit}
        isPending={createRole.isPending || updateRole.isPending}
      />

      <AlertDialog open={deleteDialogOpen} onOpenChange={setDeleteDialogOpen}>
        <AlertDialogContent>
          <AlertDialogHeader>
            <AlertDialogTitle>Delete Role</AlertDialogTitle>
            <AlertDialogDescription>
              Are you sure you want to delete the role &quot;{selectedRole?.name}&quot;?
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
  )
}