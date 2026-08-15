"use client"

import { useState, useCallback } from "react"
import { User, Pencil, Trash2, Check, X } from "lucide-react"
import { useCustomers, useCreateCustomer, useDeleteCustomer, useUpdateCustomer } from "@/modules/customers/hooks"
import { CustomerDialog } from "@/modules/customers/components/CustomerDialog"
import { DataTable, Column } from "@/shared/components/DataTable"
import { Button } from "@/shared/ui/button"
import { Badge } from "@/shared/ui/badge"
import { DeleteDialog } from "@/shared/components/DeleteDialog"
import { Plus } from "lucide-react"
import type { Customer } from "@/modules/customers/types"
import type { CreateCustomerFormData, UpdateCustomerFormData } from "@/modules/customers/schemas/customer.schema"
import type { SortDirection } from "@/shared/components/DataTable"

export function CustomersPage() {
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
  const [editingCustomer, setEditingCustomer] = useState<Customer | null>(null)
  const [deletingCustomer, setDeletingCustomer] = useState<Customer | null>(null)

  const { data, isLoading } = useCustomers({ page, pageSize, search })
  const createCustomer = useCreateCustomer()
  const updateCustomer = useUpdateCustomer()
  const deleteCustomer = useDeleteCustomer()

  const handleSearch = useCallback((value: string) => {
    setSearch(value)
    setPage(1)
  }, [])

  const handleSortChange = useCallback((key: string, direction: SortDirection) => {
    setSortKey(key)
    setSortDirection(direction)
  }, [])

  const handleOpenCreateDialog = () => {
    setEditingCustomer(null)
    setIsDialogOpen(true)
  }

  const handleOpenEditDialog = (customer: Customer) => {
    setEditingCustomer(customer)
    setIsDialogOpen(true)
  }

  const handleCloseDialog = () => {
    setIsDialogOpen(false)
    setEditingCustomer(null)
  }

  const handleDelete = (customer: Customer) => {
    setDeletingCustomer(customer)
    setDeleteDialogOpen(true)
  }

  const handleConfirmDelete = () => {
    if (deletingCustomer) {
      deleteCustomer.mutate(deletingCustomer.id, {
        onSuccess: () => {
          setDeleteDialogOpen(false)
          setDeletingCustomer(null)
        },
      })
    }
  }

  const handleSubmit = (data: CreateCustomerFormData | UpdateCustomerFormData) => {
    if (editingCustomer) {
      updateCustomer.mutate(
        { id: editingCustomer.id, data: data as UpdateCustomerFormData },
        { onSuccess: () => setIsDialogOpen(false) }
      )
    } else {
      createCustomer.mutate(data as CreateCustomerFormData, {
        onSuccess: () => setIsDialogOpen(false),
      })
    }
  }

  const columns: Column<Customer>[] = [
    {
      key: "fullName",
      header: "Customer",
      sortable: true,
      render: (customer: Customer) => (
        <div className="flex items-center gap-2">
          <div className="flex h-8 w-8 items-center justify-center rounded-full bg-muted">
            <User className="size-4 text-muted-foreground" />
          </div>
          <div>
            <p className="font-medium">{customer.fullName}</p>
            <p className="text-xs text-muted-foreground">{customer.email}</p>
          </div>
        </div>
      ),
    },
    {
      key: "phoneNumber",
      header: "Phone",
      sortable: true,
      render: (customer: Customer) => customer.phoneNumber || "-",
    },
    {
      key: "emailVerified",
      header: "Verified",
      sortable: true,
      render: (customer: Customer) =>
        customer.emailVerified ? (
          <Badge variant="success">
            <Check className="size-3 mr-1" />
            Yes
          </Badge>
        ) : (
          <Badge variant="secondary">
            <X className="size-3 mr-1" />
            No
          </Badge>
        ),
    },
    {
      key: "isActive",
      header: "Status",
      sortable: true,
      render: (customer: Customer) =>
        customer.isActive ? (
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
      render: (customer: Customer) => (
        <div className="flex justify-end gap-1">
          <Button variant="ghost" size="icon-sm" onClick={() => handleOpenEditDialog(customer)}>
            <Pencil className="h-4 w-4" />
          </Button>
          <Button variant="ghost" size="icon-sm" className="text-destructive hover:text-destructive" onClick={() => handleDelete(customer)}>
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
          <h1 className="text-2xl font-semibold">Customers</h1>
          <p className="text-sm text-muted-foreground mt-1">Manage customers</p>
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
        searchPlaceholder="Search customers..."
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

      <CustomerDialog
        isOpen={isDialogOpen}
        onClose={handleCloseDialog}
        editingCustomer={editingCustomer}
        onSubmit={handleSubmit}
        isPending={createCustomer.isPending || updateCustomer.isPending}
      />

      <DeleteDialog
        isOpen={deleteDialogOpen}
        onClose={() => setDeleteDialogOpen(false)}
        onConfirm={handleConfirmDelete}
        itemName={deletingCustomer?.fullName || ""}
        isSubmitting={deleteCustomer.isPending}
      />
    </div>
  )
}