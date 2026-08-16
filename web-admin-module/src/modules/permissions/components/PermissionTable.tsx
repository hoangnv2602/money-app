"use client"

import { Lock } from "lucide-react"
import { DataTable, Column } from "@/shared/components/DataTable"
import type { PermissionDto } from "@/modules/permissions/types"

interface PermissionTableProps {
  permissions: PermissionDto[]
  total?: number
  page?: number
  pageSize?: number
  isLoading?: boolean
  onPageChange?: (page: number) => void
  onPageSizeChange?: (pageSize: number) => void
  onSearch?: (search: string) => void
  searchValue?: string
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
  customers: "bg-blue-100 text-blue-800",
  books: "bg-yellow-100 text-yellow-800",
  categories: "bg-green-100 text-green-800",
  "subscription plans": "bg-pink-100 text-pink-800",
  "admin users": "bg-purple-100 text-purple-800",
  roles: "bg-indigo-100 text-indigo-800",
  permissions: "bg-slate-100 text-slate-800",
  dashboard: "bg-orange-100 text-orange-800",
}

function colorFor(module: string): string {
  return MODULE_COLORS[module.toLowerCase()] ?? "bg-gray-100 text-gray-800"
}

export function PermissionTable({
  permissions,
  total = 0,
  page = 1,
  pageSize = 10,
  isLoading = false,
  onPageChange,
  onPageSizeChange,
  onSearch,
  searchValue = "",
  filters = [],
  filterValues = {},
  onFilterChange,
}: PermissionTableProps) {
  const columns: Column<PermissionDto>[] = [
    {
      key: "name",
      header: "Key",
      sortable: true,
      render: (permission: PermissionDto) => (
        <span className="font-mono text-sm">{permission.name}</span>
      ),
    },
    {
      key: "displayName",
      header: "Display name",
      sortable: true,
      render: (permission: PermissionDto) => (
        <span className="font-medium">{permission.displayName}</span>
      ),
    },
    {
      key: "module",
      header: "Module",
      sortable: true,
      render: (permission: PermissionDto) => (
        <span className={`inline-flex rounded-full px-2 py-1 text-xs font-medium ${colorFor(permission.module)}`}>
          {permission.module}
        </span>
      ),
    },
  ]

  return (
    <div className="space-y-4">
      <div className="flex items-center gap-2 rounded-md border bg-muted/30 px-3 py-2 text-sm text-muted-foreground">
        <Lock className="h-4 w-4" />
        <span>
          Permissions are managed by the seeder. You can browse and search them here, but
          cannot create, edit, or delete them from the web admin.
        </span>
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
        filters={filters}
        filterValues={filterValues}
        onFilterChange={onFilterChange}
      />
    </div>
  )
}
