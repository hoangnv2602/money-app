"use client"

import { useState, useCallback } from "react"
import { Folder, Pencil, Trash2, Check, X } from "lucide-react"
import { useCategoryGroups, useCreateCategoryGroup, useDeleteCategoryGroup, useUpdateCategoryGroup } from "@/modules/category-groups/hooks"
import { CategoryGroupDialog } from "@/modules/category-groups/components/CategoryGroupDialog"
import { DataTable, Column } from "@/shared/components/DataTable"
import { Button } from "@/shared/ui/button"
import { Badge } from "@/shared/ui/badge"
import { DeleteDialog } from "@/shared/components/DeleteDialog"
import { Plus } from "lucide-react"
import type { CategoryGroup } from "@/modules/category-groups/types"
import type { CreateCategoryGroupFormData, UpdateCategoryGroupFormData } from "@/modules/category-groups/schemas"
import type { SortDirection } from "@/shared/components/DataTable"

export function CategoryGroupsPage() {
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
  const [editingGroup, setEditingGroup] = useState<CategoryGroup | null>(null)
  const [deletingGroup, setDeletingGroup] = useState<CategoryGroup | null>(null)

  const { data, isLoading } = useCategoryGroups({ page, pageSize, search })
  const createCategoryGroup = useCreateCategoryGroup()
  const updateCategoryGroup = useUpdateCategoryGroup()
  const deleteCategoryGroup = useDeleteCategoryGroup()

  const handleSearch = useCallback((value: string) => {
    setSearch(value)
    setPage(1)
  }, [])

  const handleSortChange = useCallback((key: string, direction: SortDirection) => {
    setSortKey(key)
    setSortDirection(direction)
  }, [])

  const handleOpenCreateDialog = () => {
    setEditingGroup(null)
    setIsDialogOpen(true)
  }

  const handleOpenEditDialog = (group: CategoryGroup) => {
    setEditingGroup(group)
    setIsDialogOpen(true)
  }

  const handleCloseDialog = () => {
    setIsDialogOpen(false)
    setEditingGroup(null)
  }

  const handleDelete = (group: CategoryGroup) => {
    setDeletingGroup(group)
    setDeleteDialogOpen(true)
  }

  const handleConfirmDelete = () => {
    if (deletingGroup) {
      deleteCategoryGroup.mutate(deletingGroup.id, {
        onSuccess: () => {
          setDeleteDialogOpen(false)
          setDeletingGroup(null)
        },
      })
    }
  }

  const handleSubmit = (data: CreateCategoryGroupFormData | UpdateCategoryGroupFormData) => {
    if (editingGroup) {
      updateCategoryGroup.mutate(
        { id: editingGroup.id, data: data as UpdateCategoryGroupFormData },
        { onSuccess: () => setIsDialogOpen(false) }
      )
    } else {
      createCategoryGroup.mutate(data as CreateCategoryGroupFormData, {
        onSuccess: () => setIsDialogOpen(false),
      })
    }
  }

  const columns: Column<CategoryGroup>[] = [
    {
      key: "name",
      header: "Name",
      sortable: true,
      render: (group: CategoryGroup) => (
        <div className="flex items-center gap-2">
          <Folder className="size-4 text-muted-foreground" />
          <span className="font-medium">{group.name}</span>
        </div>
      ),
    },
    {
      key: "description",
      header: "Description",
      sortable: true,
      render: (group: CategoryGroup) => group.description || "-",
    },
    {
      key: "categories",
      header: "Categories",
      sortable: true,
      render: (group: CategoryGroup) => (
        <Badge variant="secondary">{group.categories?.length || 0}</Badge>
      ),
    },
    {
      key: "isActive",
      header: "Status",
      sortable: true,
      render: (group: CategoryGroup) =>
        group.isActive ? (
          <Badge variant="success">
            <Check className="size-3 mr-1" />
            Active
          </Badge>
        ) : (
          <Badge variant="secondary">
            <X className="size-3 mr-1" />
            Inactive
          </Badge>
        ),
    },
    {
      key: "actions",
      header: "Actions",
      className: "text-right w-[100px]",
      sortable: false,
      fixed: "right",
      render: (group: CategoryGroup) => (
        <div className="flex justify-end gap-1">
          <Button variant="ghost" size="icon-sm" onClick={() => handleOpenEditDialog(group)}>
            <Pencil className="h-4 w-4" />
          </Button>
          <Button variant="ghost" size="icon-sm" className="text-destructive hover:text-destructive" onClick={() => handleDelete(group)}>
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
          <h1 className="text-2xl font-semibold">Category Groups</h1>
          <p className="text-sm text-muted-foreground mt-1">Manage category groups</p>
        </div>
        <Button onClick={handleOpenCreateDialog}>
          <Plus className="size-4 mr-1.5" />
          Create
        </Button>
      </div>

      <DataTable
        data={data?.items || []}
        columns={columns}
        isLoading={isLoading}
        page={page}
        pageSize={pageSize}
        total={data?.total || 0}
        onPageChange={setPage}
        onPageSizeChange={setPageSize}
        searchPlaceholder="Search category groups..."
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

      <CategoryGroupDialog
        isOpen={isDialogOpen}
        onClose={handleCloseDialog}
        editingGroup={editingGroup}
        onSubmit={handleSubmit}
        isPending={createCategoryGroup.isPending || updateCategoryGroup.isPending}
      />

      <DeleteDialog
        isOpen={deleteDialogOpen}
        onClose={() => setDeleteDialogOpen(false)}
        onConfirm={handleConfirmDelete}
        itemName={deletingGroup?.name || ""}
        isSubmitting={deleteCategoryGroup.isPending}
      />
    </div>
  )
}