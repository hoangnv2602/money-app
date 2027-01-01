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
  [TransferOrderStatus.Pending]: { label: "Chưa chuyển", variant: "secondary" },
  [TransferOrderStatus.Reported]: { label: "Chờ xác nhận", variant: "warning" },
  [TransferOrderStatus.Paid]: { label: "Đã nhận tiền", variant: "success" },
  [TransferOrderStatus.Rejected]: { label: "Đã từ chối", variant: "destructive" },
  [TransferOrderStatus.Cancelled]: { label: "Đã đổi gói", variant: "secondary" },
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
    { key: "code", header: "Mã chuyển khoản", render: (order) => <span className="font-mono font-medium">{order.code}</span> },
    {
      key: "customer",
      header: "Khách hàng",
      render: (order) => (
        <div>
          <p className="font-medium">{order.customerName}</p>
          <p className="text-xs text-muted-foreground">{order.customerEmail}</p>
        </div>
      ),
    },
    { key: "planName", header: "Gói" },
    { key: "amount", header: "Số tiền", render: (order) => <span className="font-semibold">{money(order.amount)}</span> },
    { key: "createdAt", header: "Ngày", render: (order) => time(order.reportedAt ?? order.createdAt) },
    {
      key: "status",
      header: "Trạng thái",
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
                Từ chối
              </Button>
            )}
            <Button size="sm" onClick={() => setAsking({ order, action: "confirm" })}>
              Xác nhận đã nhận tiền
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
        searchPlaceholder="Tìm theo mã, tên hoặc email…"
        searchValue={search}
        onSearch={(value) => {
          setSearch(value)
          setPage(1)
        }}
        emptyMessage="Không có đơn nào"
        filters={[
          {
            key: "status",
            label: "Trạng thái",
            type: "select",
            options: [
              { label: "Tất cả", value: "all" },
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
              <DialogTitle>{asking.action === "confirm" ? "Xác nhận đã nhận tiền?" : "Từ chối đơn này?"}</DialogTitle>
              <DialogDescription>
                {asking.action === "confirm"
                  ? `Kiểm tra sao kê có khoản ${money(asking.order.amount)} với nội dung ${asking.order.code}. Xác nhận xong, ${asking.order.planName} được mở ngay cho ${asking.order.customerEmail}.`
                  : `Khách sẽ thấy đơn ${asking.order.code} chưa nhận được tiền. Tiền về sau thì vẫn xác nhận được.`}
              </DialogDescription>
            </DialogHeader>
            <DialogFooter>
              <Button variant="outline" disabled={pending} onClick={() => setAsking(null)}>
                Huỷ
              </Button>
              <Button
                variant={asking.action === "confirm" ? "default" : "destructive"}
                disabled={pending}
                onClick={() =>
                  (asking.action === "confirm" ? confirm : reject).mutate(asking.order.id, { onSettled: () => setAsking(null) })
                }
              >
                {asking.action === "confirm" ? "Xác nhận và mở gói" : "Từ chối"}
              </Button>
            </DialogFooter>
          </DialogContent>
        )}
      </Dialog>
    </>
  )
}
