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
  customers: "bg-blue-500/10 text-blue-700 dark:text-blue-300",
  categories: "bg-green-500/10 text-green-700 dark:text-green-300",
  "subscription plans": "bg-pink-500/10 text-pink-700 dark:text-pink-300",
  "admin users": "bg-purple-500/10 text-purple-700 dark:text-purple-300",
  roles: "bg-indigo-500/10 text-indigo-700 dark:text-indigo-300",
  permissions: "bg-secondary text-foreground",
  dashboard: "bg-orange-500/10 text-orange-700 dark:text-orange-300",
}

function colorFor(module: string): string {
  return MODULE_COLORS[module.toLowerCase()] ?? "bg-secondary text-muted-foreground"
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
      <div className="flex items-center gap-2 rounded-xl bg-primary/10 px-3 py-2 text-sm text-muted-foreground">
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
