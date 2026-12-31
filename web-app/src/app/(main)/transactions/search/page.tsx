import type { Metadata } from "next"
import { SearchPage } from "@/modules/transactions"

export const metadata: Metadata = { title: "Tìm giao dịch" }

export default function Page() {
  return <SearchPage />
}
