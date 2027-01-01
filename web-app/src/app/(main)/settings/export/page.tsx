import type { Metadata } from "next"
import { ExportPage } from "@/modules/data-files"

export const metadata: Metadata = { title: "Xuất giao dịch" }

export default function Page() {
  return <ExportPage />
}
