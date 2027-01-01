import { BankAccountCard, TransferOrderTable } from "@/modules/payments/components"

export function PaymentsPage() {
  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-2xl font-bold">Đơn chuyển khoản</h1>
        <p className="mt-1 text-sm text-muted-foreground">Đối chiếu tiền về và mở gói khách mua trên web</p>
      </div>
      <BankAccountCard />
      <TransferOrderTable />
    </div>
  )
}
