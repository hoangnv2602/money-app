import type { Metadata } from "next"
import { OverviewPage } from "@/modules/overview"

export const metadata: Metadata = { title: "Tổng quan" }

export default function Page() {
  return <OverviewPage />
}
