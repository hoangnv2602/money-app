import type { Metadata } from "next"
import { ReportsPage } from "@/modules/reports"

export const metadata: Metadata = { title: "Báo cáo" }

export default function Page() {
  return <ReportsPage />
}
