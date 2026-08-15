"use client"

import { useState } from "react"
import { usePermissions, useCreatePermission, useUpdatePermission, useDeletePermission } from "@/modules/permissions/hooks"
import { PermissionTable, PermissionDialog } from "@/modules/permissions/components"
import type { PermissionDto } from "@/modules/permissions/types"
import type { CreatePermissionFormData, UpdatePermissionFormData } from "@/modules/permissions/schemas"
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

export function PermissionsPage() {
  const { data: permissions = [], isLoading, error } = usePermissions()
  const createPermission = useCreatePermission()
  const updatePermission = useUpdatePermission()
  const deletePermission = useDeletePermission()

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
  const [selectedPermission, setSelectedPermission] = useState<PermissionDto | null>(null)

  const handleSearch = (value: string) => {
    setSearch(value)
    setPage(1)
  }

  const handleSortChange = (key: string, direction: SortDirection) => {
    setSortKey(key)
    setSortDirection(direction)
  }

  const handleAddNew = () => {
    setSelectedPermission(null)
    setDialogOpen(true)
  }

  const handleEdit = (permission: PermissionDto) => {
    setSelectedPermission(permission)
    setDialogOpen(true)
  }

  const handleDelete = (permission: PermissionDto) => {
    setSelectedPermission(permission)
    setDeleteDialogOpen(true)
  }

  const handleSubmit = (data: CreatePermissionFormData | UpdatePermissionFormData) => {
    if (selectedPermission) {
      updatePermission.mutate(
        { id: selectedPermission.id, data },
        { onSuccess: () => setDialogOpen(false) }
      )
    } else {
      createPermission.mutate(data as CreatePermissionFormData, {
        onSuccess: () => setDialogOpen(false),
      })
    }
  }

  const handleConfirmDelete = () => {
    if (selectedPermission) {
      deletePermission.mutate(selectedPermission.id, {
        onSuccess: () => setDeleteDialogOpen(false),
      })
    }
  }

  if (isLoading) {
    return (
      <div className="flex items-center justify-center h-64">
        <div className="animate-spin rounded-full h-8 w-8 border-b-2 border-primary" />
      </div>
    )
  }

  if (error) {
    return (
      <div className="flex items-center justify-center h-64 text-destructive">
        Failed to load permissions: {error.message}
      </div>
    )
  }

  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-2xl font-semibold">Permission Management</h1>
        <p className="text-sm text-muted-foreground mt-0.5">
          Manage system permissions and access control
        </p>
      </div>

      <PermissionTable
        permissions={permissions}
        total={permissions.length}
        page={page}
        pageSize={pageSize}
        isLoading={isLoading}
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

      <PermissionDialog
        open={dialogOpen}
        onOpenChange={setDialogOpen}
        permission={selectedPermission}
        onSubmit={handleSubmit}
        isPending={createPermission.isPending || updatePermission.isPending}
      />

      <AlertDialog open={deleteDialogOpen} onOpenChange={setDeleteDialogOpen}>
        <AlertDialogContent>
          <AlertDialogHeader>
            <AlertDialogTitle>Delete Permission</AlertDialogTitle>
            <AlertDialogDescription>
              Are you sure you want to delete the permission &quot;{selectedPermission?.name}&quot;?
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