"use client"

import { useState, useCallback } from "react"
import { Plus } from "lucide-react"
import {
  useSubscriptionPlans,
  useCreateSubscriptionPlan,
  useUpdateSubscriptionPlan,
  useDeleteSubscriptionPlan,
} from "@/modules/subscription-plans/hooks"
import { SubscriptionPlanTable, SubscriptionPlanDialog } from "@/modules/subscription-plans/components"
import { DeleteDialog } from "@/shared/components"
import { Button } from "@/shared/ui/button"
import { applyLocalTable } from "@/shared/utils"
import type { SortDirection } from "@/shared/components/DataTable"
import type { SubscriptionPlanDto } from "@/modules/subscription-plans/types"
import type { SubscriptionPlanFormData } from "@/modules/subscription-plans/schemas"

export function SubscriptionPlansPage() {
  const [dialogOpen, setDialogOpen] = useState(false)
  const [deleteDialogOpen, setDeleteDialogOpen] = useState(false)
  const [selectedPlan, setSelectedPlan] = useState<SubscriptionPlanDto | null>(null)

  const [page, setPage] = useState(1)
  const [pageSize, setPageSize] = useState(10)
  const [search, setSearch] = useState("")
  const [sortKey, setSortKey] = useState("")
  const [sortDirection, setSortDirection] = useState<SortDirection>(null)
  const [filterValues, setFilterValues] = useState<Record<string, string>>({
    isActive: "all",
  })

  const { data: plans = [], isLoading } = useSubscriptionPlans()
  const { rows, total } = applyLocalTable(plans, {
    search,
    searchText: (plan) => plan.name,
    isActive: filterValues.isActive,
    sortKey,
    sortDirection,
    page,
    pageSize,
  })
  const createPlan = useCreateSubscriptionPlan()
  const updatePlan = useUpdateSubscriptionPlan()
  const deletePlan = useDeleteSubscriptionPlan()

  const handleSearch = useCallback((value: string) => {
    setSearch(value)
    setPage(1)
  }, [])

  const handleSortChange = useCallback((key: string, direction: SortDirection) => {
    setSortKey(key)
    setSortDirection(direction)
  }, [])

  const handleAddNew = () => {
    setSelectedPlan(null)
    setDialogOpen(true)
  }

  const handleEdit = (plan: SubscriptionPlanDto) => {
    setSelectedPlan(plan)
    setDialogOpen(true)
  }

  const handleDelete = (plan: SubscriptionPlanDto) => {
    setSelectedPlan(plan)
    setDeleteDialogOpen(true)
  }

  const handleSubmit = (data: SubscriptionPlanFormData) => {
    if (selectedPlan) {
      updatePlan.mutate(
        // null nghĩa là "không đổi" với API, nên bỏ khuyến mãi phải gửi 0.
        { id: selectedPlan.id, data: { ...data, discountedPrice: data.discountedPrice ?? 0 } },
        { onSuccess: () => setDialogOpen(false) }
      )
    } else {
      createPlan.mutate(data, {
        onSuccess: () => setDialogOpen(false),
      })
    }
  }

  const handleConfirmDelete = () => {
    if (selectedPlan) {
      deletePlan.mutate(selectedPlan.id, {
        onSuccess: () => setDeleteDialogOpen(false),
      })
    }
  }

  return (
    <div className="space-y-6">
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-2xl font-bold">Gói đăng ký</h1>
          <p className="text-sm text-muted-foreground mt-1">
            Quản lý các gói và giá bán
          </p>
        </div>
        <Button onClick={handleAddNew}>
          <Plus className="size-4 mr-1.5" />
          Thêm gói
        </Button>
      </div>

      <SubscriptionPlanTable
        plans={rows}
        total={total}
        page={page}
        pageSize={pageSize}
        isLoading={isLoading}
        onEdit={handleEdit}
        onDelete={handleDelete}
        onPageChange={setPage}
        onPageSizeChange={setPageSize}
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

      <SubscriptionPlanDialog
        open={dialogOpen}
        onOpenChange={setDialogOpen}
        plan={selectedPlan}
        onSubmit={handleSubmit}
        isPending={createPlan.isPending || updatePlan.isPending}
      />

      <DeleteDialog
        isOpen={deleteDialogOpen}
        onClose={() => setDeleteDialogOpen(false)}
        onConfirm={handleConfirmDelete}
        itemName={selectedPlan?.name || ""}
        isSubmitting={deletePlan.isPending}
      />
    </div>
  )
}