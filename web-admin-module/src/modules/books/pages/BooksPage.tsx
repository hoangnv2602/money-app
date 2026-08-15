"use client"

import { useState, useCallback } from "react"
import { BookOpen, Pencil, Trash2, Check, X } from "lucide-react"
import { useBooks, useCreateBook, useDeleteBook, useUpdateBook } from "@/modules/books/hooks"
import { BookDialog } from "@/modules/books/components/BookDialog"
import { DataTable, Column } from "@/shared/components/DataTable"
import { Button } from "@/shared/ui/button"
import { Badge } from "@/shared/ui/badge"
import { DeleteDialog } from "@/shared/components/DeleteDialog"
import { Plus } from "lucide-react"
import type { Book } from "@/modules/books/types"
import type { CreateBookFormData, UpdateBookFormData } from "@/modules/books/schemas"
import type { SortDirection } from "@/shared/components/DataTable"

export function BooksPage() {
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
  const [editingBook, setEditingBook] = useState<Book | null>(null)
  const [deletingBook, setDeletingBook] = useState<Book | null>(null)

  const { data, isLoading } = useBooks({ page, pageSize, search })
  const createBook = useCreateBook()
  const updateBook = useUpdateBook()
  const deleteBook = useDeleteBook()

  const handleSearch = useCallback((value: string) => {
    setSearch(value)
    setPage(1)
  }, [])

  const handleSortChange = useCallback((key: string, direction: SortDirection) => {
    setSortKey(key)
    setSortDirection(direction)
  }, [])

  const handleOpenCreateDialog = () => {
    setEditingBook(null)
    setIsDialogOpen(true)
  }

  const handleOpenEditDialog = (book: Book) => {
    setEditingBook(book)
    setIsDialogOpen(true)
  }

  const handleCloseDialog = () => {
    setIsDialogOpen(false)
    setEditingBook(null)
  }

  const handleDelete = (book: Book) => {
    setDeletingBook(book)
    setDeleteDialogOpen(true)
  }

  const handleConfirmDelete = () => {
    if (deletingBook) {
      deleteBook.mutate(deletingBook.id, {
        onSuccess: () => {
          setDeleteDialogOpen(false)
          setDeletingBook(null)
        },
      })
    }
  }

  const handleSubmit = (data: CreateBookFormData | UpdateBookFormData) => {
    if (editingBook) {
      updateBook.mutate(
        { id: editingBook.id, data: data as UpdateBookFormData },
        { onSuccess: () => setIsDialogOpen(false) }
      )
    } else {
      createBook.mutate(data as CreateBookFormData, {
        onSuccess: () => setIsDialogOpen(false),
      })
    }
  }

  const columns: Column<Book>[] = [
    {
      key: "name",
      header: "Name",
      sortable: true,
      render: (book: Book) => (
        <div className="flex items-center gap-2">
          <BookOpen className="size-4 text-muted-foreground" />
          <span className="font-medium">{book.name}</span>
        </div>
      ),
    },
    {
      key: "description",
      header: "Description",
      sortable: true,
      render: (book: Book) => book.description || "-",
    },
    {
      key: "isDefault",
      header: "Default",
      sortable: true,
      render: (book: Book) =>
        book.isDefault ? (
          <Badge variant="success">Yes</Badge>
        ) : (
          <Badge variant="secondary">No</Badge>
        ),
    },
    {
      key: "isActive",
      header: "Status",
      sortable: true,
      render: (book: Book) =>
        book.isActive ? (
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
      render: (book: Book) => (
        <div className="flex justify-end gap-1">
          <Button variant="ghost" size="icon-sm" onClick={() => handleOpenEditDialog(book)}>
            <Pencil className="h-4 w-4" />
          </Button>
          <Button variant="ghost" size="icon-sm" className="text-destructive hover:text-destructive" onClick={() => handleDelete(book)}>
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
          <h1 className="text-2xl font-semibold">Books</h1>
          <p className="text-sm text-muted-foreground mt-1">Manage books</p>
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
        searchPlaceholder="Search books..."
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

      <BookDialog
        isOpen={isDialogOpen}
        onClose={handleCloseDialog}
        editingBook={editingBook}
        onSubmit={handleSubmit}
        isPending={createBook.isPending || updateBook.isPending}
      />

      <DeleteDialog
        isOpen={deleteDialogOpen}
        onClose={() => setDeleteDialogOpen(false)}
        onConfirm={handleConfirmDelete}
        itemName={deletingBook?.name || ""}
        isSubmitting={deleteBook.isPending}
      />
    </div>
  )
}