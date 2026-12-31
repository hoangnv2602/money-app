"use client"

import { useState } from "react"
import { useConfirmOrder, useRejectOrder, useTransferOrders } from "@/modules/payments/hooks"
import { TransferOrderStatus, type TransferOrderDto } from "@/modules/payments/types"
import { DataTable, type Column } from "@/shared/components/DataTable"
import { useDebounce } from "@/shared/hooks"
import { Badge } from "@/shared/ui/badge"
import { Button } from "@/shared/ui/button"
import { Dialog, DialogContent, DialogDescription, DialogFooter, DialogHeader, DialogTitle } from "@/shared/ui/dialog"

const STATUS = {
  [TransferOrderStatus.Pending]: { label: "Not paid yet", variant: "secondary" },
  [TransferOrderStatus.Reported]: { label: "Needs review", variant: "warning" },
  [TransferOrderStatus.Paid]: { label: "Paid", variant: "success" },
  [TransferOrderStatus.Rejected]: { label: "Rejected", variant: "destructive" },
  [TransferOrderStatus.Cancelled]: { label: "Plan changed", variant: "secondary" },
} as const

const money = (amount: number) => `${amount.toLocaleString("vi-VN")} đ`
const time = (value: string) => new Date(value).toLocaleString("vi-VN", { dateStyle: "short", timeStyle: "short" })

type Asking = { order: TransferOrderDto; action: "confirm" | "reject" }

export function TransferOrderTable() {
  const [page, setPage] = useState(1)
  const [pageSize, setPageSize] = useState(10)
  const [status, setStatus] = useState("all")
  const [search, setSearch] = useState("")
  const [asking, setAsking] = useState<Asking | null>(null)
  const query = useTransferOrders({ page, pageSize, status, search: useDebounce(search, 300) })
  const confirm = useConfirmOrder()
  const reject = useRejectOrder()
  const pending = confirm.isPending || reject.isPending

  const columns: Column<TransferOrderDto>[] = [
    { key: "code", header: "Transfer code", render: (order) => <span className="font-mono font-medium">{order.code}</span> },
    {
      key: "customer",
      header: "Customer",
      render: (order) => (
        <div>
          <p className="font-medium">{order.customerName}</p>
          <p className="text-xs text-muted-foreground">{order.customerEmail}</p>
        </div>
      ),
    },
    { key: "planName", header: "Plan" },
    { key: "amount", header: "Amount", render: (order) => <span className="font-semibold">{money(order.amount)}</span> },
    { key: "createdAt", header: "Date", render: (order) => time(order.reportedAt ?? order.createdAt) },
    {
      key: "status",
      header: "Status",
      render: (order) => {
        const item = STATUS[order.status as keyof typeof STATUS]
        return <Badge variant={item?.variant ?? "secondary"}>{item?.label ?? order.status}</Badge>
      },
    },
    {
      key: "actions",
      header: "",
      className: "text-right",
      render: (order) => {
        const open = order.status === TransferOrderStatus.Pending || order.status === TransferOrderStatus.Reported
        // Đơn đã từ chối hoặc đã huỷ vẫn xác nhận được: tiền có thể về trễ.
        return order.status === TransferOrderStatus.Paid ? null : (
          <div className="flex justify-end gap-2">
            {open && (
              <Button size="sm" variant="outline" onClick={() => setAsking({ order, action: "reject" })}>
                Reject
              </Button>
            )}
            <Button size="sm" onClick={() => setAsking({ order, action: "confirm" })}>
              Confirm payment
            </Button>
          </div>
        )
      },
    },
  ]

  return (
    <>
      {query.error && <p className="text-sm text-destructive">{query.error.message}</p>}
      <DataTable
        data={query.data?.items ?? []}
        columns={columns}
        isLoading={query.isLoading}
        page={page}
        pageSize={pageSize}
        total={query.data?.total ?? 0}
        onPageChange={setPage}
        onPageSizeChange={(size) => {
          setPageSize(size)
          setPage(1)
        }}
        searchPlaceholder="Search code, name or email..."
        searchValue={search}
        onSearch={(value) => {
          setSearch(value)
          setPage(1)
        }}
        emptyMessage="No orders found"
        filters={[
          {
            key: "status",
            label: "Status",
            type: "select",
            options: [
              { label: "All", value: "all" },
              ...Object.entries(STATUS).map(([value, { label }]) => ({ value, label })),
            ],
          },
        ]}
        filterValues={{ status }}
        onFilterChange={(_, value) => {
          setStatus(value)
          setPage(1)
        }}
      />

      <Dialog open={!!asking} onOpenChange={(open) => !open && !pending && setAsking(null)}>
        {asking && (
          <DialogContent className="sm:max-w-md">
            <DialogHeader>
              <DialogTitle>{asking.action === "confirm" ? "Confirm this payment?" : "Reject this order?"}</DialogTitle>
              <DialogDescription>
                {asking.action === "confirm"
                  ? `Check that the bank statement shows ${money(asking.order.amount)} with the note ${asking.order.code}. ${asking.order.planName} is activated for ${asking.order.customerEmail} right away.`
                  : `The customer will see that no payment was received for ${asking.order.code}. You can still confirm it later if the money arrives.`}
              </DialogDescription>
            </DialogHeader>
            <DialogFooter>
              <Button variant="outline" disabled={pending} onClick={() => setAsking(null)}>
                Cancel
              </Button>
              <Button
                variant={asking.action === "confirm" ? "default" : "destructive"}
                disabled={pending}
                onClick={() =>
                  (asking.action === "confirm" ? confirm : reject).mutate(asking.order.id, { onSettled: () => setAsking(null) })
                }
              >
                {asking.action === "confirm" ? "Confirm and activate" : "Reject"}
              </Button>
            </DialogFooter>
          </DialogContent>
        )}
      </Dialog>
    </>
  )
}
