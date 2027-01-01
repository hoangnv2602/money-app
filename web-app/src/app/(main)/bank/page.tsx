import type { Metadata } from "next"
import { BankPage } from "@/modules/bank"

export const metadata: Metadata = { title: "Giao dịch từ ngân hàng" }

export default function Page() {
  return <BankPage />
}
