"use client"

import { useState, useCallback } from "react"
import { Coins, Pencil, Trash2, Check, X, Plus } from "lucide-react"
import { useCurrencies, useCreateCurrency, useUpdateCurrency, useDeleteCurrency } from "@/modules/currencies/hooks"
import { CurrencyDialog } from "@/modules/currencies/components"
import { DataTable, Column } from "@/shared/components/DataTable"
import { Button } from "@/shared/ui/button"
import { Badge } from "@/shared/ui/badge"
import { DeleteDialog } from "@/shared/components"
import type { Currency } from "@/modules/currencies/types"
import type { CreateCurrencyFormData, UpdateCurrencyFormData } from "@/modules/currencies/schemas"
import type { SortDirection } from "@/shared/components/DataTable"

export function CurrenciesPage() {
  const [page, setPage] = useState(1)
  const [pageSize, setPageSize] = useState(10)
  const [search, setSearch] = useState("")
  const [sortKey, setSortKey] = useState("")
  const [sortDirection, setSortDirection] = useState<SortDirection>(null)

  const [isDialogOpen, setIsDialogOpen] = useState(false)
  const [deleteDialogOpen, setDeleteDialogOpen] = useState(false)
  const [editingCurrency, setEditingCurrency] = useState<Currency | null>(null)
  const [deletingCurrency, setDeletingCurrency] = useState<Currency | null>(null)

  const { data, isLoading } = useCurrencies({ page, pageSize, search })
  const createCurrency = useCreateCurrency()
  const updateCurrency = useUpdateCurrency()
  const deleteCurrency = useDeleteCurrency()

  const handleSearch = useCallback((value: string) => {
    setSearch(value)
    setPage(1)
  }, [])

  const handleSortChange = useCallback((key: string, direction: SortDirection) => {
    setSortKey(key)
    setSortDirection(direction)
  }, [])

  const handleOpenCreateDialog = () => {
    setEditingCurrency(null)
    setIsDialogOpen(true)
  }

  const handleOpenEditDialog = (currency: Currency) => {
    setEditingCurrency(currency)
    setIsDialogOpen(true)
  }

  const handleCloseDialog = () => {
    setIsDialogOpen(false)
    setEditingCurrency(null)
  }

  const handleDelete = (currency: Currency) => {
    setDeletingCurrency(currency)
    setDeleteDialogOpen(true)
  }

  const handleConfirmDelete = () => {
    if (deletingCurrency) {
      deleteCurrency.mutate(deletingCurrency.id, {
        onSuccess: () => {
          setDeleteDialogOpen(false)
          setDeletingCurrency(null)
        },
      })
    }
  }

  const handleSubmit = (data: CreateCurrencyFormData | UpdateCurrencyFormData) => {
    if (editingCurrency) {
      updateCurrency.mutate(
        { id: editingCurrency.id, data: data as UpdateCurrencyFormData },
        { onSuccess: () => setIsDialogOpen(false) }
      )
    } else {
      createCurrency.mutate(data as CreateCurrencyFormData, {
        onSuccess: () => setIsDialogOpen(false),
      })
    }
  }

  const columns: Column<Currency>[] = [
    {
      key: "code",
      header: "Mã",
      sortable: true,
      render: (currency: Currency) => (
        <div className="flex items-center gap-2">
          <Coins className="size-4 text-muted-foreground" />
          <span className="font-mono font-medium">{currency.code}</span>
        </div>
      ),
    },
    {
      key: "name",
      header: "Tên",
      sortable: true,
      render: (currency: Currency) => currency.name,
    },
    {
      key: "symbol",
      header: "Ký hiệu",
      sortable: false,
      render: (currency: Currency) => currency.symbol,
    },
    {
      key: "isActive",
      header: "Trạng thái",
      sortable: true,
      render: (currency: Currency) =>
        currency.isActive ? (
          <Badge variant="success">
            <Check className="size-3 mr-1" />
            Đang bật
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
      render: (currency: Currency) => (
        <div className="flex justify-end gap-1">
          <Button variant="ghost" size="icon-sm" onClick={() => handleOpenEditDialog(currency)}>
            <Pencil className="h-4 w-4" />
          </Button>
          <Button
            variant="ghost"
            size="icon-sm"
            className="text-destructive hover:text-destructive"
            onClick={() => handleDelete(currency)}
          >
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
          <h1 className="text-2xl font-semibold">Đơn vị tiền tệ</h1>
          <p className="text-sm text-muted-foreground mt-1">
            Quản lý danh sách đơn vị tiền tệ hiện trong bảng chọn khi người dùng tạo ví.
          </p>
        </div>
        <Button onClick={handleOpenCreateDialog}>
          <Plus className="size-4 mr-1.5" />
          Thêm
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
        searchPlaceholder="Tìm theo mã hoặc tên..."
        onSearch={handleSearch}
        searchValue={search}
        sortKey={sortKey}
        sortDirection={sortDirection}
        onSortChange={handleSortChange}
      />

      <CurrencyDialog
        isOpen={isDialogOpen}
        onClose={handleCloseDialog}
        editingCurrency={editingCurrency}
        onSubmit={handleSubmit}
        isPending={createCurrency.isPending || updateCurrency.isPending}
      />

      <DeleteDialog
        isOpen={deleteDialogOpen}
        onClose={() => setDeleteDialogOpen(false)}
        onConfirm={handleConfirmDelete}
        itemName={deletingCurrency?.name || ""}
        isSubmitting={deleteCurrency.isPending}
      />
    </div>
  )
}
