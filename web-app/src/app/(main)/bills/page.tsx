import type { Metadata } from "next"
import { BillsPage } from "@/modules/recurring"

export const metadata: Metadata = { title: "Hoá đơn" }

export default function Page() {
  return <BillsPage />
}
