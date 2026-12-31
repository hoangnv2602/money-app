"use client"

import { Pencil, Trash2, Check, X, Star, Clock } from "lucide-react"
import { DataTable, Column } from "@/shared/components/DataTable"
import { Button } from "@/shared/ui/button"
import { Badge } from "@/shared/ui/badge"
import type { SubscriptionPlanDto } from "@/modules/subscription-plans/types"
import { formatDuration, formatPrice } from "@/modules/subscription-plans/utils"

interface SubscriptionPlanTableProps {
  plans: SubscriptionPlanDto[]
  total?: number
  page?: number
  pageSize?: number
  isLoading?: boolean
  onEdit: (plan: SubscriptionPlanDto) => void
  onDelete: (plan: SubscriptionPlanDto) => void
  onPageChange?: (page: number) => void
  onPageSizeChange?: (pageSize: number) => void
  onSearch?: (search: string) => void
  searchValue?: string
  sortKey?: string
  sortDirection?: "asc" | "desc" | null
  onSortChange?: (key: string, direction: "asc" | "desc" | null) => void
  filters?: {
    key: string
    label: string
    type: "text" | "select"
    options?: { label: string; value: string }[]
  }[]
  filterValues?: Record<string, string>
  onFilterChange?: (key: string, value: string) => void
}

export function SubscriptionPlanTable({
  plans,
  total = 0,
  page = 1,
  pageSize = 10,
  isLoading = false,
  onEdit,
  onDelete,
  onPageChange,
  onPageSizeChange,
  onSearch,
  searchValue = "",
  sortKey,
  sortDirection,
  onSortChange,
  filters = [],
  filterValues = {},
  onFilterChange,
}: SubscriptionPlanTableProps) {
  const columns: Column<SubscriptionPlanDto>[] = [
    {
      key: "name",
      header: "Plan",
      sortable: true,
      render: (plan: SubscriptionPlanDto) => (
        <div className="flex items-center gap-3">
          <div className="flex h-10 w-10 items-center justify-center rounded-lg bg-primary/10">
            <Star className="size-5 text-primary" />
          </div>
          <p className="font-medium">{plan.name}</p>
        </div>
      ),
    },
    {
      key: "price",
      header: "Price",
      sortable: true,
      render: (plan: SubscriptionPlanDto) => (
        <div>
          <p className="font-semibold">{formatPrice(plan.discountedPrice ?? plan.price)}</p>
          {plan.discountedPrice != null && (
            <p className="text-xs text-muted-foreground line-through">{formatPrice(plan.price)}</p>
          )}
        </div>
      ),
    },
    {
      key: "durationDays",
      header: "Duration",
      sortable: true,
      render: (plan: SubscriptionPlanDto) => (
        <div className="flex items-center gap-1.5 text-sm text-muted-foreground">
          <Clock className="size-4" />
          {formatDuration(plan.durationDays)}
        </div>
      ),
    },
    {
      key: "maxDevices",
      header: "Devices",
      sortable: true,
      render: (plan: SubscriptionPlanDto) => (
        <span className="text-sm">{plan.maxDevices}</span>
      ),
    },
    {
      key: "isActive",
      header: "Status",
      sortable: true,
      render: (plan: SubscriptionPlanDto) =>
        plan.isActive ? (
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
      render: (plan: SubscriptionPlanDto) => (
        <div className="flex justify-end gap-1">
          <Button variant="ghost" size="icon-sm" onClick={() => onEdit(plan)}>
            <Pencil className="h-4 w-4" />
          </Button>
          <Button variant="ghost" size="icon-sm" className="text-destructive hover:text-destructive" onClick={() => onDelete(plan)}>
            <Trash2 className="h-4 w-4" />
          </Button>
        </div>
      ),
    },
  ]

  return (
    <DataTable
      data={plans}
      columns={columns}
      isLoading={isLoading}
      page={page}
      pageSize={pageSize}
      total={total}
      onPageChange={onPageChange}
      onPageSizeChange={onPageSizeChange}
      onSearch={onSearch}
      searchValue={searchValue}
      searchPlaceholder="Search plans..."
      emptyMessage="No subscription plans found"
      sortKey={sortKey}
      sortDirection={sortDirection}
      onSortChange={onSortChange}
      filters={filters}
      filterValues={filterValues}
      onFilterChange={onFilterChange}
    />
  )
}