import type { Metadata } from "next"
import { TransactionsPage } from "@/modules/transactions"

export const metadata: Metadata = { title: "Sổ giao dịch" }

export default function Page() {
  return <TransactionsPage />
}
