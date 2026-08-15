"use client"

import { useState, useCallback } from "react"
import { Package, Pencil, Trash2 } from "lucide-react"
import { useProducts, useCreateProduct, useDeleteProduct, useUpdateProduct } from "@/modules/products/hooks"
import { ProductDialog } from "@/modules/products/components"
import { DataTable, Column } from "@/shared/components/DataTable"
import { Button } from "@/shared/ui/button"
import { Badge } from "@/shared/ui/badge"
import { DeleteDialog } from "@/shared/components/DeleteDialog"
import { Plus } from "lucide-react"
import type { Product } from "@/modules/products/types"
import type { CreateProductFormData, UpdateProductFormData } from "@/modules/products/schemas/product.schema"
import type { SortDirection } from "@/shared/components/DataTable"

export function ProductsPage() {
  const [page, setPage] = useState(1)
  const [pageSize, setPageSize] = useState(10)
  const [search, setSearch] = useState("")
  const [sortKey, setSortKey] = useState("")
  const [sortDirection, setSortDirection] = useState<SortDirection>(null)
  const [filterValues, setFilterValues] = useState<Record<string, string>>({
    status: "all",
  })

  const [isDialogOpen, setIsDialogOpen] = useState(false)
  const [deleteDialogOpen, setDeleteDialogOpen] = useState(false)
  const [editingProduct, setEditingProduct] = useState<Product | null>(null)
  const [deletingProduct, setDeletingProduct] = useState<Product | null>(null)

  const { data, isLoading } = useProducts({ page, pageSize, search })
  const createProduct = useCreateProduct()
  const updateProduct = useUpdateProduct()
  const deleteProduct = useDeleteProduct()

  const handleSearch = useCallback((value: string) => {
    setSearch(value)
    setPage(1)
  }, [])

  const handleSortChange = useCallback((key: string, direction: SortDirection) => {
    setSortKey(key)
    setSortDirection(direction)
  }, [])

  const handleOpenCreateDialog = () => {
    setEditingProduct(null)
    setIsDialogOpen(true)
  }

  const handleOpenEditDialog = (product: Product) => {
    setEditingProduct(product)
    setIsDialogOpen(true)
  }

  const handleCloseDialog = () => {
    setIsDialogOpen(false)
    setEditingProduct(null)
  }

  const handleDelete = (product: Product) => {
    setDeletingProduct(product)
    setDeleteDialogOpen(true)
  }

  const handleConfirmDelete = () => {
    if (deletingProduct) {
      deleteProduct.mutate(deletingProduct.id, {
        onSuccess: () => {
          setDeleteDialogOpen(false)
          setDeletingProduct(null)
        },
      })
    }
  }

  const handleSubmit = (data: CreateProductFormData | UpdateProductFormData) => {
    if (editingProduct) {
      updateProduct.mutate(
        { id: editingProduct.id, data: data as UpdateProductFormData },
        { onSuccess: () => setIsDialogOpen(false) }
      )
    } else {
      createProduct.mutate(data as CreateProductFormData, {
        onSuccess: () => setIsDialogOpen(false),
      })
    }
  }

  const formatPrice = (price: number) => {
    return new Intl.NumberFormat("vi-VN").format(price) + " đ"
  }

  const columns: Column<Product>[] = [
    {
      key: "name",
      header: "Product",
      sortable: true,
      render: (product: Product) => (
        <div className="flex items-center gap-2">
          <div className="flex h-8 w-8 items-center justify-center rounded-full bg-muted">
            <Package className="size-4 text-muted-foreground" />
          </div>
          <div className="max-w-[250px]">
            <p className="font-medium truncate">{product.name}</p>
            {product.description && (
              <p className="text-xs text-muted-foreground truncate">{product.description}</p>
            )}
          </div>
        </div>
      ),
    },
    {
      key: "price",
      header: "Price",
      sortable: true,
      render: (product: Product) => (
        <span className="font-medium">{formatPrice(product.price)}</span>
      ),
    },
    {
      key: "categoryName",
      header: "Category",
      sortable: true,
      render: (product: Product) => product.categoryName || "-",
    },
    {
      key: "isActive",
      header: "Status",
      sortable: true,
      render: (product: Product) =>
        product.isActive ? (
          <Badge variant="success">Active</Badge>
        ) : (
          <Badge variant="secondary">Inactive</Badge>
        ),
    },
    {
      key: "actions",
      header: "Actions",
      className: "text-right w-[100px]",
      sortable: false,
      fixed: "right",
      render: (product: Product) => (
        <div className="flex justify-end gap-1">
          <Button variant="ghost" size="icon-sm" onClick={() => handleOpenEditDialog(product)}>
            <Pencil className="h-4 w-4" />
          </Button>
          <Button variant="ghost" size="icon-sm" className="text-destructive hover:text-destructive" onClick={() => handleDelete(product)}>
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
          <h1 className="text-2xl font-semibold">Products</h1>
          <p className="text-sm text-muted-foreground mt-1">Manage products</p>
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
        searchPlaceholder="Search products..."
        onSearch={handleSearch}
        searchValue={search}
        sortKey={sortKey}
        sortDirection={sortDirection}
        onSortChange={handleSortChange}
        filters={[
          {
            key: "status",
            label: "Status",
            type: "select",
            options: [
              { label: "All", value: "all" },
              { label: "Active", value: "active" },
              { label: "Inactive", value: "inactive" },
            ],
          },
        ]}
        filterValues={filterValues}
        onFilterChange={(key, value) => setFilterValues((prev) => ({ ...prev, [key]: value }))}
      />

      <ProductDialog
        isOpen={isDialogOpen}
        onClose={handleCloseDialog}
        editingProduct={editingProduct}
        onSubmit={handleSubmit}
        isPending={createProduct.isPending || updateProduct.isPending}
      />

      <DeleteDialog
        isOpen={deleteDialogOpen}
        onClose={() => setDeleteDialogOpen(false)}
        onConfirm={handleConfirmDelete}
        itemName={deletingProduct?.name || ""}
        isSubmitting={deleteProduct.isPending}
      />
    </div>
  )
}