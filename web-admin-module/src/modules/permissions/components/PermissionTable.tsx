"use client"

import { Eye, Pencil, Trash2, Plus } from "lucide-react"
import { DataTable, Column } from "@/shared/components/DataTable"
import { Button } from "@/shared/ui/button"
import type { PermissionDto } from "@/modules/permissions/types"

interface PermissionTableProps {
  permissions: PermissionDto[]
  total?: number
  page?: number
  pageSize?: number
  isLoading?: boolean
  onEdit: (permission: PermissionDto) => void
  onDelete: (permission: PermissionDto) => void
  onAddNew: () => void
  onPageChange?: (page: number) => void
  onPageSizeChange?: (pageSize: number) => void
  onSearch?: (search: string) => void
  searchValue?: string
  sortKey?: string
  sortDirection?: "asc" | "desc" | null
  onSortChange?: (key: string, direction: "asc" | "desc" | null) => void
  filters?: {
    key: string
    label: string
    type: "text" | "select"
    options?: { label: string; value: string }[]
  }[]
  filterValues?: Record<string, string>
  onFilterChange?: (key: string, value: string) => void
}

const MODULE_COLORS: Record<string, string> = {
  users: "bg-blue-100 text-blue-800",
  roles: "bg-purple-100 text-purple-800",
  categories: "bg-green-100 text-green-800",
  books: "bg-yellow-100 text-yellow-800",
  subscriptions: "bg-pink-100 text-pink-800",
  settings: "bg-gray-100 text-gray-800",
}

export function PermissionTable({
  permissions,
  total = 0,
  page = 1,
  pageSize = 10,
  isLoading = false,
  onEdit,
  onDelete,
  onAddNew,
  onPageChange,
  onPageSizeChange,
  onSearch,
  searchValue = "",
  sortKey,
  sortDirection,
  onSortChange,
  filters = [],
  filterValues = {},
  onFilterChange,
}: PermissionTableProps) {
  const columns: Column<PermissionDto>[] = [
    {
      key: "name",
      header: "Name",
      sortable: true,
      render: (permission: PermissionDto) => (
        <span className="font-medium">{permission.name}</span>
      ),
    },
    {
      key: "module",
      header: "Module",
      sortable: true,
      render: (permission: PermissionDto) => (
        <span className={`inline-flex rounded-full px-2 py-1 text-xs font-medium ${MODULE_COLORS[permission.module.toLowerCase()] || "bg-gray-100 text-gray-800"}`}>
          {permission.module}
        </span>
      ),
    },
    {
      key: "description",
      header: "Description",
      sortable: true,
      render: (permission: PermissionDto) => permission.description || "-",
    },
    {
      key: "permissions",
      header: "Permissions",
      render: (permission: PermissionDto) => (
        <div className="flex gap-1">
          {permission.canView && (
            <span className="inline-flex items-center rounded bg-green-100 px-2 py-0.5 text-xs text-green-800">
              <Eye className="mr-1 h-3 w-3" />
              View
            </span>
          )}
          {permission.canCreate && (
            <span className="inline-flex items-center rounded bg-blue-100 px-2 py-0.5 text-xs text-blue-800">
              +
            </span>
          )}
          {permission.canUpdate && (
            <span className="inline-flex items-center rounded bg-yellow-100 px-2 py-0.5 text-xs text-yellow-800">
              /
            </span>
          )}
          {permission.canDelete && (
            <span className="inline-flex items-center rounded bg-red-100 px-2 py-0.5 text-xs text-red-800">
              x
            </span>
          )}
        </div>
      ),
    },
    {
      key: "actions",
      header: "Actions",
      className: "text-right w-[100px]",
      sortable: false,
      fixed: "right",
      render: (permission: PermissionDto) => (
        <div className="flex justify-end gap-1">
          <Button variant="ghost" size="icon-sm" onClick={() => onEdit(permission)}>
            <Pencil className="h-4 w-4" />
          </Button>
          <Button variant="ghost" size="icon-sm" className="text-destructive hover:text-destructive" onClick={() => onDelete(permission)}>
            <Trash2 className="h-4 w-4" />
          </Button>
        </div>
      ),
    },
  ]

  return (
    <div className="space-y-4">
      <div className="flex justify-end">
        <Button onClick={onAddNew} size="sm">
          <Plus className="h-4 w-4 mr-2" />
          Add Permission
        </Button>
      </div>

      <DataTable
        data={permissions}
        columns={columns}
        isLoading={isLoading}
        page={page}
        pageSize={pageSize}
        total={total}
        onPageChange={onPageChange}
        onPageSizeChange={onPageSizeChange}
        onSearch={onSearch}
        searchValue={searchValue}
        searchPlaceholder="Search permissions..."
        emptyMessage="No permissions found"
        sortKey={sortKey}
        sortDirection={sortDirection}
        onSortChange={onSortChange}
        filters={filters}
        filterValues={filterValues}
        onFilterChange={onFilterChange}
      />
    </div>
  )
}