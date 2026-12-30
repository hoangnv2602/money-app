"use client"

import * as React from "react"
import { Inbox, Search, ArrowUpDown, ArrowUp, ArrowDown } from "lucide-react"
import { cn } from "@/shared/utils"
import { Button } from "@/shared/ui/button"
import { Input } from "@/shared/ui/input"
import { Card, CardContent } from "@/shared/ui/card"
import { Sheet, SheetContent, SheetHeader, SheetTitle, SheetDescription, SheetFooter } from "@/shared/ui/sheet"
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "@/shared/ui/select"
import {
  Table,
  TableBody,
  TableCell,
  TableFooter,
  TableHead,
  TableHeader,
  TableRow,
} from "@/shared/ui/table"
import { ChevronLeft, ChevronRight, SlidersHorizontal } from "lucide-react"

export type SortDirection = "asc" | "desc" | null

export interface Column<T> {
  key: string
  header: string
  render?: (row: T) => React.ReactNode
  className?: string
  sortable?: boolean
  fixed?: "left" | "right"
}

export interface FilterConfig {
  key: string
  label: string
  type: "text" | "select"
  options?: { label: string; value: string }[]
  placeholder?: string
}

export interface DataTableProps<T> {
  data: T[]
  columns: Column<T>[]
  isLoading?: boolean
  emptyMessage?: string
  className?: string

  // Pagination
  page?: number
  pageSize?: number
  total?: number
  onPageChange?: (page: number) => void
  onPageSizeChange?: (pageSize: number) => void
  pageSizeOptions?: number[]

  // Search
  searchPlaceholder?: string
  onSearch?: (value: string) => void
  searchValue?: string

  // Filters
  filters?: FilterConfig[]
  filterValues?: Record<string, string>
  onFilterChange?: (key: string, value: string) => void
  onApplyFilters?: () => void

  // Sort
  sortKey?: string
  sortDirection?: SortDirection
  onSortChange?: (key: string, direction: SortDirection) => void

  // Mobile card rendering
  renderMobileCard?: (item: T) => React.ReactNode
}

export function DataTable<T extends { id: string }>({
  data,
  columns,
  isLoading = false,
  emptyMessage = "No data found",
  className,
  page = 1,
  pageSize = 10,
  total = 0,
  onPageChange,
  onPageSizeChange,
  pageSizeOptions = [10, 25, 50, 100],
  searchPlaceholder = "Search...",
  onSearch,
  searchValue = "",
  filters = [],
  filterValues = {},
  onFilterChange,
  onApplyFilters,
  sortKey,
  sortDirection,
  onSortChange,
  renderMobileCard,
}: DataTableProps<T>) {
  const [filterOpen, setFilterOpen] = React.useState(false)
  const [localSearchValue, setLocalSearchValue] = React.useState(searchValue)

  const totalPages = Math.ceil(total / pageSize)

  const handleSearch = (value: string) => {
    setLocalSearchValue(value)
    onSearch?.(value)
  }

  const handleApplyFilter = () => {
    onApplyFilters?.()
    setFilterOpen(false)
  }

  const handleResetFilters = () => {
    Object.keys(filterValues).forEach((key) => {
      onFilterChange?.(key, key === "search" ? "" : "all")
    })
    onApplyFilters?.()
  }

  const handleSort = (key: string) => {
    if (!onSortChange) return

    let newDirection: SortDirection = "asc"
    if (sortKey === key) {
      if (sortDirection === "asc") {
        newDirection = "desc"
      } else if (sortDirection === "desc") {
        newDirection = null
      }
    }

    onSortChange(key, newDirection)
  }

  const getSortIcon = (key: string) => {
    if (sortKey !== key || !sortDirection) {
      return <ArrowUpDown className="size-4 text-muted-foreground" />
    }
    return sortDirection === "asc"
      ? <ArrowUp className="size-4" />
      : <ArrowDown className="size-4" />
  }

  return (
    <Card className={className}>
      <CardContent className="p-0">
        {/* Toolbar */}
        <div className="px-4 py-3 border-b">
          {/* Search + Filter + Pagination row */}
          <div className="flex flex-wrap items-center justify-between gap-4">
            {/* Left: Search */}
            <div className="flex items-center gap-2">
              {onSearch && (
                <div className="relative flex-1 max-w-sm">
                  <Search className="absolute left-3 top-1/2 -translate-y-1/2 size-4 text-muted-foreground" />
                  <Input
                    placeholder={searchPlaceholder}
                    value={localSearchValue}
                    onChange={(e) => handleSearch(e.target.value)}
                    onKeyDown={(e) => e.key === "Enter" && onSearch?.(localSearchValue)}
                    className="pl-9 h-9"
                  />
                </div>
              )}
            </div>

            {/* Right: Pagination controls — always visible */}
              <div className="flex flex-wrap items-center gap-3">
                {/* Filter button */}
                {filters.length > 0 && (
                  <Button variant="outline" size="sm" onClick={() => setFilterOpen(true)}>
                    <SlidersHorizontal className="size-4 mr-1.5" />
                    Filter
                  </Button>
                )}

                {/* Per page select */}
                <div className="flex items-center gap-2">
                  <span className="text-sm text-muted-foreground whitespace-nowrap">Per Page:</span>
                  <Select
                    value={String(pageSize)}
                    onValueChange={(val) => {
                      onPageSizeChange?.(Number(val))
                      onPageChange?.(1)
                    }}
                  >
                    <SelectTrigger className="h-8 w-20">
                      <SelectValue />
                    </SelectTrigger>
                    <SelectContent>
                      {pageSizeOptions.map((size) => (
                        <SelectItem key={size} value={String(size)}>
                          {size}
                        </SelectItem>
                      ))}
                    </SelectContent>
                  </Select>
                </div>

                {/* Page number input */}
                <div className="flex items-center gap-1">
                  <span className="text-sm text-muted-foreground">Go to</span>
                  <Input
                    type="number"
                    min={1}
                    max={Math.max(1, totalPages)}
                    value={page}
                    onChange={(e) => {
                      const val = parseInt(e.target.value)
                      if (val >= 1 && val <= totalPages) {
                        onPageChange?.(val)
                      }
                    }}
                    className="h-8 w-16 text-center"
                  />
                </div>

                {/* Prev/Next buttons */}
                <Button variant="outline" size="icon-sm" onClick={() => onPageChange?.(page - 1)} disabled={page <= 1}>
                  <ChevronLeft className="size-4" />
                </Button>
                <Button variant="outline" size="icon-sm" onClick={() => onPageChange?.(page + 1)} disabled={page >= Math.max(1, totalPages)}>
                  <ChevronRight className="size-4" />
                </Button>
              </div>
          </div>
        </div>

        {/* Mobile Card Layout */}
        {renderMobileCard && (
          <div className="md:hidden p-4 space-y-3">
            {isLoading ? (
              <div className="flex items-center justify-center py-8">
                <div className="animate-spin rounded-full h-6 w-6 border-b-2 border-primary" />
              </div>
            ) : data.length === 0 ? (
              <div className="flex flex-col items-center justify-center py-12 text-muted-foreground">
                <Inbox className="size-12 mb-3 opacity-20" />
                <p className="font-medium">{emptyMessage}</p>
              </div>
            ) : (
              data.map((item) => renderMobileCard(item))
            )}
          </div>
        )}

        {/* Desktop Table */}
        <div className="relative overflow-x-auto">
          {isLoading && (
            <div className="absolute inset-0 bg-background/50 z-10 flex items-center justify-center">
              <div className="animate-spin rounded-full h-6 w-6 border-b-2 border-primary" />
            </div>
          )}
          <Table>
            <TableHeader>
              <TableRow className="hover:bg-transparent">
                {columns.map((col) => (
                  <TableHead
                    key={col.key}
                    className={cn(
                      "h-11",
                      col.className,
                      onSortChange && col.sortable && "cursor-pointer select-none hover:bg-muted/50",
                      col.fixed === "right" && "sticky right-0 bg-background z-10",
                      col.fixed === "left" && "sticky left-0 bg-background z-10"
                    )}
                    onClick={() => col.sortable && handleSort(col.key)}
                  >
                    <div className="flex items-center gap-1">
                      {col.header}
                      {onSortChange && col.sortable && getSortIcon(col.key)}
                    </div>
                  </TableHead>
                ))}
              </TableRow>
            </TableHeader>
            <TableBody>
              {data.length === 0 ? (
                <TableRow>
                  <TableCell colSpan={columns.length} className="h-48 text-center">
                    <div className="flex flex-col items-center justify-center text-muted-foreground">
                      <Inbox className="size-12 mb-3 opacity-20" />
                      <p className="font-medium">{emptyMessage}</p>
                    </div>
                  </TableCell>
                </TableRow>
              ) : (
                data.map((item) => (
                  <TableRow key={item.id}>
                    {columns.map((col) => (
                      <TableCell key={col.key} className={cn(col.className, col.fixed === "right" && "sticky right-0 bg-background z-10", col.fixed === "left" && "sticky left-0 bg-background z-10")}>
                        {col.render ? col.render(item) : String((item as Record<string, unknown>)[col.key] ?? "")}
                      </TableCell>
                    ))}
                  </TableRow>
                ))
              )}
            </TableBody>
            {/* Table Footer with results count */}
            {total > 0 && (
              <TableFooter className="border-t bg-muted/50">
                <TableRow>
                  <TableCell colSpan={columns.length} className="py-2 px-4">
                    <p className="text-sm text-muted-foreground text-left">
                      Showing <span className="font-medium">{(page - 1) * pageSize + 1}</span> to{" "}
                      <span className="font-medium">{Math.min(page * pageSize, total)}</span> of{" "}
                      <span className="font-medium">{total}</span> results
                    </p>
                  </TableCell>
                </TableRow>
              </TableFooter>
            )}
          </Table>
        </div>

        {/* Filter Sheet */}
        {filters.length > 0 && (
          <Sheet open={filterOpen} onOpenChange={setFilterOpen}>
            <SheetContent side="right" className="w-80">
              <SheetHeader>
                <SheetTitle>Filters</SheetTitle>
                <SheetDescription>Filter results by the following criteria</SheetDescription>
              </SheetHeader>
              <div className="px-4 py-6 space-y-6">
                {filters.map((filter) => (
                  <div key={filter.key} className="space-y-2">
                    <label className="text-sm font-medium">{filter.label}</label>
                    {filter.type === "select" ? (
                      <Select
                        value={filterValues[filter.key] || "all"}
                        onValueChange={(val) => onFilterChange?.(filter.key, val || "all")}
                      >
                        <SelectTrigger>
                          <SelectValue>
                            {filterValues[filter.key] && filterValues[filter.key] !== "all"
                              ? filter.options?.find((o) => o.value === filterValues[filter.key])?.label || filterValues[filter.key]
                              : filter.placeholder || "Select..."}
                          </SelectValue>
                        </SelectTrigger>
                        <SelectContent>
                          <SelectItem value="all">All</SelectItem>
                          {filter.options?.map((option) => (
                            <SelectItem key={option.value} value={option.value}>
                              {option.label}
                            </SelectItem>
                          ))}
                        </SelectContent>
                      </Select>
                    ) : (
                      <Input
                        placeholder={filter.placeholder || `Enter ${filter.label.toLowerCase()}...`}
                        value={filterValues[filter.key] || ""}
                        onChange={(e) => onFilterChange?.(filter.key, e.target.value)}
                      />
                    )}
                  </div>
                ))}
              </div>
              <SheetFooter className="flex-row gap-2 px-4">
                <Button variant="outline" onClick={handleResetFilters} className="flex-1">
                  Reset
                </Button>
                <Button onClick={() => {
                  handleApplyFilter()
                  setFilterOpen(false)
                }} className="flex-1">
                  Apply
                </Button>
              </SheetFooter>
            </SheetContent>
          </Sheet>
        )}
      </CardContent>
    </Card>
  )
}