import type { Metadata } from "next"
import { DebtsPage } from "@/modules/debts"

export const metadata: Metadata = { title: "Sổ nợ" }

export default function Page() {
  return <DebtsPage />
}
