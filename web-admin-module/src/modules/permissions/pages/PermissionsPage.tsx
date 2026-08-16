"use client"

import { useState, useCallback, useMemo } from "react"
import { usePermissions } from "@/modules/permissions/hooks"
import { PermissionTable } from "@/modules/permissions/components"
import { useDebounce } from "@/shared/hooks"

export function PermissionsPage() {
  const [page, setPage] = useState(1)
  const [pageSize, setPageSize] = useState(10)
  const [search, setSearch] = useState("")
  const debouncedSearch = useDebounce(search, 300)
  const [moduleFilter, setModuleFilter] = useState("all")

  const { data, isLoading, error } = usePermissions({
    page,
    pageSize,
    search: debouncedSearch,
    module: moduleFilter,
  })

  // Lấy danh sách module distinct từ data đang hiển thị + cache cũ nếu có
  const modules = useMemo(() => {
    if (!data?.items) return []
    const set = new Set(data.items.map((p) => p.module))
    return Array.from(set).sort()
  }, [data?.items])

  const handleSearch = useCallback((value: string) => {
    setSearch(value)
    setPage(1)
  }, [])

  const handlePageChange = useCallback((p: number) => setPage(p), [])

  const handlePageSizeChange = useCallback((s: number) => {
    setPageSize(s)
    setPage(1)
  }, [])

  const handleModuleChange = useCallback((value: string) => {
    setModuleFilter(value)
    setPage(1)
  }, [])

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
          Permissions are defined by developers and synced via the database seeder.
          They cannot be created, edited, or deleted from the web admin.
        </p>
      </div>

      <PermissionTable
        permissions={data?.items || []}
        total={data?.total || 0}
        page={page}
        pageSize={pageSize}
        isLoading={isLoading}
        onPageChange={handlePageChange}
        onPageSizeChange={handlePageSizeChange}
        onSearch={handleSearch}
        searchValue={search}
        filters={[
          {
            key: "module",
            label: "Module",
            type: "select",
            options: [
              { label: "All modules", value: "all" },
              ...modules.map((m) => ({ label: m, value: m })),
            ],
          },
        ]}
        filterValues={{ module: moduleFilter }}
        onFilterChange={(_key, value) => handleModuleChange(value)}
        readOnly
      />
    </div>
  )
}
