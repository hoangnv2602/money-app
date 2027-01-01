import type { Metadata } from "next"
import { RecurringPage } from "@/modules/recurring"

export const metadata: Metadata = { title: "Giao dịch định kỳ" }

export default function Page() {
  return <RecurringPage />
}
