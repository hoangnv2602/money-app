"use client"

import { Shield, Pencil, Trash2, Plus } from "lucide-react"
import { DataTable, Column } from "@/shared/components/DataTable"
import { Button } from "@/shared/ui/button"
import type { RoleDto } from "@/modules/roles/types"
import { statusColor, statusLabel } from "@/modules/roles/utils"

interface RoleTableProps {
  roles: RoleDto[]
  total?: number
  page?: number
  pageSize?: number
  isLoading?: boolean
  onEdit: (role: RoleDto) => void
  onDelete: (role: RoleDto) => void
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

export function RoleTable({
  roles,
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
}: RoleTableProps) {
  const columns: Column<RoleDto>[] = [
    {
      key: "name",
      header: "Tên",
      sortable: true,
      render: (role: RoleDto) => (
        <div className="flex items-center gap-2">
          <Shield className="size-4 text-muted-foreground" />
          <span className="font-medium">{role.name}</span>
        </div>
      ),
    },
    {
      key: "description",
      header: "Mô tả",
      sortable: true,
      render: (role: RoleDto) => role.description || "-",
    },
    {
      key: "type",
      header: "Loại",
      sortable: true,
      render: (role: RoleDto) => (
        <span
          className={`inline-flex items-center gap-1 rounded-full px-2 py-1 text-xs font-medium ${
            role.isAllAccess
              ? "bg-warning/10 text-warning"
              : "bg-secondary text-muted-foreground"
          }`}
        >
          {role.isAllAccess ? "Toàn quyền" : "Tự chọn"}
        </span>
      ),
    },
    {
      key: "permissions",
      header: "Quyền",
      render: (role: RoleDto) => {
        if (role.isAllAccess) {
          return (
            <span className="text-xs text-muted-foreground">
              Toàn quyền
            </span>
          );
        }
        return (
          <div className="flex flex-wrap gap-1">
            {role.permissions && role.permissions.length > 0 ? (
              <>
                {role.permissions.slice(0, 3).map((perm) => (
                  <span key={perm.id} className="inline-flex rounded bg-secondary px-2 py-0.5 text-xs">
                    {perm.name}
                  </span>
                ))}
                {role.permissions.length > 3 && (
                  <span className="inline-flex rounded bg-secondary px-2 py-0.5 text-xs">
                    +{role.permissions.length - 3} quyền khác
                  </span>
                )}
              </>
            ) : (
              <span className="text-xs text-muted-foreground">Chưa có quyền nào</span>
            )}
          </div>
        );
      },
    },
    {
      key: "isActive",
      header: "Trạng thái",
      sortable: true,
      render: (role: RoleDto) => (
        <span className={`inline-flex rounded-full px-2 py-1 text-xs font-medium ${statusColor(role.isActive)}`}>
          {statusLabel(role.isActive)}
        </span>
      ),
    },
    {
      key: "actions",
      header: "Thao tác",
      className: "text-right w-[100px]",
      sortable: false,
      fixed: "right",
      render: (role: RoleDto) => (
        <div className="flex justify-end gap-1">
          <Button variant="ghost" size="icon-sm" onClick={() => onEdit(role)}>
            <Pencil className="h-4 w-4" />
          </Button>
          <Button variant="ghost" size="icon-sm" className="text-destructive hover:text-destructive" onClick={() => onDelete(role)}>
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
          Thêm vai trò
        </Button>
      </div>

      <DataTable
        data={roles}
        columns={columns}
        isLoading={isLoading}
        page={page}
        pageSize={pageSize}
        total={total}
        onPageChange={onPageChange}
        onPageSizeChange={onPageSizeChange}
        onSearch={onSearch}
        searchValue={searchValue}
        searchPlaceholder="Tìm vai trò…"
        emptyMessage="Không có vai trò nào"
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