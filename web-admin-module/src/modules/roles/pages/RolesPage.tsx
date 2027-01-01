"use client"

import { useState, useCallback } from "react"
import { useRouter } from "next/navigation"
import { useRoles, useDeleteRole } from "@/modules/roles/hooks"
import { RoleTable } from "@/modules/roles/components"
import type { RoleDto } from "@/modules/roles/types"
import { useDebounce } from "@/shared/hooks"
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
  const router = useRouter()
  const [page, setPage] = useState(1)
  const [pageSize, setPageSize] = useState(10)
  const [search, setSearch] = useState("")
  const debouncedSearch = useDebounce(search, 300)
  const [filterValues, setFilterValues] = useState<Record<string, string>>({
    isActive: "all",
  })

  const { data, isLoading, error } = useRoles({
    page,
    pageSize,
    search: debouncedSearch,
    isActive: filterValues.isActive,
  })
  // Tạo/sửa vai trò nằm ở trang riêng (/roles/new, /roles/[id]/edit), trang này chỉ xoá.
  const deleteRole = useDeleteRole()

  const handleSearch = useCallback((value: string) => {
    setSearch(value)
    setPage(1)
  }, [])

  const handlePageChange = useCallback((p: number) => {
    setPage(p)
  }, [])

  const handlePageSizeChange = useCallback((s: number) => {
    setPageSize(s)
    setPage(1)
  }, [])

  const handleFilterChange = useCallback((key: string, value: string) => {
    setFilterValues((prev) => ({ ...prev, [key]: value }))
    setPage(1)
  }, [])

  const [deleteDialogOpen, setDeleteDialogOpen] = useState(false)
  const [selectedRole, setSelectedRole] = useState<RoleDto | null>(null)

  const handleAddNew = () => router.push("/roles/new")

  const handleEdit = (role: RoleDto) => router.push(`/roles/${role.id}/edit`)

  const handleDelete = (role: RoleDto) => {
    setSelectedRole(role)
    setDeleteDialogOpen(true)
  }

  const handleConfirmDelete = () => {
    if (selectedRole) {
      deleteRole.mutate(selectedRole.id, {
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
        Không tải được danh sách vai trò: {error.message}
      </div>
    )
  }

  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-2xl font-bold">Vai trò</h1>
        <p className="text-sm text-muted-foreground mt-0.5">
          Quản lý vai trò và quyền của từng vai trò
        </p>
      </div>

      <RoleTable
        roles={data?.items || []}
        total={data?.total || 0}
        page={page}
        pageSize={pageSize}
        isLoading={isLoading}
        onEdit={handleEdit}
        onDelete={handleDelete}
        onAddNew={handleAddNew}
        onPageChange={handlePageChange}
        onPageSizeChange={handlePageSizeChange}
        onSearch={handleSearch}
        searchValue={search}
        filters={[
          {
            key: "isActive",
            label: "Trạng thái",
            type: "select",
            options: [
              { label: "Tất cả", value: "all" },
              { label: "Đang hoạt động", value: "true" },
              { label: "Đã tắt", value: "false" },
            ],
          },
        ]}
        filterValues={filterValues}
        onFilterChange={handleFilterChange}
      />

      <AlertDialog open={deleteDialogOpen} onOpenChange={setDeleteDialogOpen}>
        <AlertDialogContent>
          <AlertDialogHeader>
            <AlertDialogTitle>Xoá vai trò</AlertDialogTitle>
            <AlertDialogDescription>
              Xoá vai trò &quot;{selectedRole?.name}&quot;? Việc này không hoàn tác được.
            </AlertDialogDescription>
          </AlertDialogHeader>
          <AlertDialogFooter>
            <AlertDialogCancel>Huỷ</AlertDialogCancel>
            <AlertDialogAction
              onClick={handleConfirmDelete}
              className="bg-destructive text-destructive-foreground hover:bg-destructive/90"
            >
              Xoá
            </AlertDialogAction>
          </AlertDialogFooter>
        </AlertDialogContent>
      </AlertDialog>
    </div>
  )
}
