import type { Metadata } from "next"
import { BudgetsPage } from "@/modules/budgets"

export const metadata: Metadata = { title: "Ngân sách" }

export default function Page() {
  return <BudgetsPage />
}
