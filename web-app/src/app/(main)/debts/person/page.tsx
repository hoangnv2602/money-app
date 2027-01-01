import type { Metadata } from "next"
import { DebtPersonPage } from "@/modules/debts"

export const metadata: Metadata = { title: "Sổ nợ" }

export default function Page() {
  return <DebtPersonPage />
}
