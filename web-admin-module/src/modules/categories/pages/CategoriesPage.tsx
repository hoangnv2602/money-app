"use client"

import { useState, useCallback } from "react"
import { Pencil, Trash2, Check, X } from "lucide-react"
import { useCategories, useCreateCategory, useDeleteCategory, useUpdateCategory } from "@/modules/categories/hooks"
import { CategoryDialog, CategoryIcon } from "@/modules/categories/components"
import { DataTable, Column } from "@/shared/components/DataTable"
import { Button } from "@/shared/ui/button"
import { Badge } from "@/shared/ui/badge"
import { DeleteDialog } from "@/shared/components"
import { Plus } from "lucide-react"
import { CATEGORY_TYPES } from "@/modules/categories/constants"
import type { Category } from "@/modules/categories/types"
import type { CategoryFormData } from "@/modules/categories/schemas"
import { applyLocalTable } from "@/shared/utils"
import type { SortDirection } from "@/shared/components/DataTable"

export function CategoriesPage() {
  const [page, setPage] = useState(1)
  const [pageSize, setPageSize] = useState(10)
  const [search, setSearch] = useState("")
  const [sortKey, setSortKey] = useState("")
  const [sortDirection, setSortDirection] = useState<SortDirection>(null)
  const [filterValues, setFilterValues] = useState<Record<string, string>>({
    isActive: "all",
  })

  const [isDialogOpen, setIsDialogOpen] = useState(false)
  const [deleteDialogOpen, setDeleteDialogOpen] = useState(false)
  const [editingCategory, setEditingCategory] = useState<Category | null>(null)
  const [deletingCategory, setDeletingCategory] = useState<Category | null>(null)

  const { data, isLoading } = useCategories()
  // API trả cho quản trị cả danh mục riêng của từng khách hàng.
  const systemCategories = data?.items.filter((category) => category.isSystem) ?? []
  const { rows, total } = applyLocalTable(systemCategories, {
    search,
    searchText: (category) => category.name,
    isActive: filterValues.isActive,
    sortKey,
    sortDirection,
    page,
    pageSize,
  })
  const createCategory = useCreateCategory()
  const updateCategory = useUpdateCategory()
  const deleteCategory = useDeleteCategory()

  const handleSearch = useCallback((value: string) => {
    setSearch(value)
    setPage(1)
  }, [])

  const handleSortChange = useCallback((key: string, direction: SortDirection) => {
    setSortKey(key)
    setSortDirection(direction)
  }, [])

  const handleOpenCreateDialog = () => {
    setEditingCategory(null)
    setIsDialogOpen(true)
  }

  const handleOpenEditDialog = (category: Category) => {
    setEditingCategory(category)
    setIsDialogOpen(true)
  }

  const handleCloseDialog = () => {
    setIsDialogOpen(false)
    setEditingCategory(null)
  }

  const handleDelete = (category: Category) => {
    setDeletingCategory(category)
    setDeleteDialogOpen(true)
  }

  const handleConfirmDelete = () => {
    if (deletingCategory) {
      deleteCategory.mutate(deletingCategory.id, {
        onSuccess: () => {
          setDeleteDialogOpen(false)
          setDeletingCategory(null)
        },
      })
    }
  }

  const handleSubmit = (data: CategoryFormData) => {
    if (editingCategory) {
      updateCategory.mutate(
        { id: editingCategory.id, data },
        { onSuccess: () => setIsDialogOpen(false) }
      )
    } else {
      createCategory.mutate(data, {
        onSuccess: () => setIsDialogOpen(false),
      })
    }
  }

  const columns: Column<Category>[] = [
    {
      key: "name",
      header: "Tên",
      sortable: true,
      render: (cat: Category) => (
        <div className="flex items-center gap-2">
          <CategoryIcon icon={cat.icon} name={cat.name} color={cat.color} className="size-9" />
          <span className="font-medium">{cat.name}</span>
        </div>
      ),
    },
    {
      key: "parentCategoryName",
      header: "Danh mục cha",
      sortable: true,
      render: (cat: Category) => cat.parentCategoryName || "-",
    },
    {
      key: "categoryGroupName",
      header: "Nhóm",
      sortable: true,
      render: (cat: Category) => cat.categoryGroupName || "-",
    },
    {
      key: "transactionType",
      header: "Loại",
      sortable: true,
      render: (cat: Category) => (
        <Badge variant="outline">
          {CATEGORY_TYPES[cat.transactionType] ?? "-"}
        </Badge>
      ),
    },
    {
      key: "isActive",
      header: "Trạng thái",
      sortable: true,
      render: (cat: Category) =>
        cat.isActive ? (
          <Badge variant="success">
            <Check className="size-3 mr-1" />
            Đang hoạt động
          </Badge>
        ) : (
          <Badge variant="secondary">
            <X className="size-3 mr-1" />
            Đã tắt
          </Badge>
        ),
    },
    {
      key: "actions",
      header: "Thao tác",
      className: "text-right w-[100px]",
      sortable: false,
      fixed: "right",
      render: (cat: Category) => (
        <div className="flex justify-end gap-1">
          <Button variant="ghost" size="icon-sm" onClick={() => handleOpenEditDialog(cat)}>
            <Pencil className="h-4 w-4" />
          </Button>
          <Button variant="ghost" size="icon-sm" className="text-destructive hover:text-destructive" onClick={() => handleDelete(cat)}>
            <Trash2 className="h-4 w-4" />
          </Button>
        </div>
      ),
    },
  ]

  return (
    <div className="space-y-6">
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-2xl font-bold">Danh mục</h1>
          <p className="text-sm text-muted-foreground mt-1">Danh mục có sẵn cho mọi người dùng</p>
        </div>
        <Button onClick={handleOpenCreateDialog}>
          <Plus className="size-4 mr-1.5" />
          Thêm
        </Button>
      </div>

      <DataTable
        data={rows}
        columns={columns}
        isLoading={isLoading}
        page={page}
        pageSize={pageSize}
        total={total}
        onPageChange={setPage}
        onPageSizeChange={setPageSize}
        searchPlaceholder="Tìm danh mục…"
        onSearch={handleSearch}
        searchValue={search}
        sortKey={sortKey}
        sortDirection={sortDirection}
        onSortChange={handleSortChange}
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
        onFilterChange={(key, value) => {
          setFilterValues((prev) => ({ ...prev, [key]: value }))
          setPage(1)
        }}
      />

      <CategoryDialog
        isOpen={isDialogOpen}
        onClose={handleCloseDialog}
        editingCategory={editingCategory}
        categories={systemCategories}
        onSubmit={handleSubmit}
        isPending={createCategory.isPending || updateCategory.isPending}
      />

      <DeleteDialog
        isOpen={deleteDialogOpen}
        onClose={() => setDeleteDialogOpen(false)}
        onConfirm={handleConfirmDelete}
        itemName={deletingCategory?.name || ""}
        isSubmitting={deleteCategory.isPending}
      />
    </div>
  )
}
