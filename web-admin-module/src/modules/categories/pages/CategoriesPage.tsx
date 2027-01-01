"use client"

import { useState, useCallback } from "react"
import { Pencil, Trash2, Tag, Check, X } from "lucide-react"
import { useCategories, useCreateCategory, useDeleteCategory, useUpdateCategory } from "@/modules/categories/hooks"
import { CategoryDialog } from "@/modules/categories/components/CategoryDialog"
import { DataTable, Column } from "@/shared/components/DataTable"
import { Button } from "@/shared/ui/button"
import { Badge } from "@/shared/ui/badge"
import { DeleteDialog } from "@/shared/components"
import { Plus } from "lucide-react"
import { CATEGORY_TYPES } from "@/modules/categories/constants"
import type { Category } from "@/modules/categories/types"
import type { CreateCategoryFormData, UpdateCategoryFormData } from "@/modules/categories/schemas"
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
  const { rows, total } = applyLocalTable(data?.items ?? [], {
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

  const handleSubmit = (data: CreateCategoryFormData | UpdateCategoryFormData) => {
    if (editingCategory) {
      updateCategory.mutate(
        { id: editingCategory.id, data: data as UpdateCategoryFormData },
        { onSuccess: () => setIsDialogOpen(false) }
      )
    } else {
      createCategory.mutate(data as CreateCategoryFormData, {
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
          <Tag className="size-4 text-muted-foreground" />
          <span className="font-medium">{cat.name}</span>
        </div>
      ),
    },
    {
      key: "description",
      header: "Mô tả",
      sortable: true,
      render: (cat: Category) => cat.description || "-",
    },
    {
      key: "transactionType",
      header: "Loại",
      sortable: true,
      render: (cat: Category) => (
        <Badge variant="outline">
          {CATEGORY_TYPES[cat.transactionType ?? 0] ?? "-"}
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