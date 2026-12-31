import { BankAccountCard, TransferOrderTable } from "@/modules/payments/components"

export function PaymentsPage() {
  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-2xl font-bold">Bank Transfers</h1>
        <p className="mt-1 text-sm text-muted-foreground">Match incoming transfers and activate plans bought on the web</p>
      </div>
      <BankAccountCard />
      <TransferOrderTable />
    </div>
  )
}
