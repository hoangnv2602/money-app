import type { Metadata } from "next"
import { CalendarPage } from "@/modules/transactions"

export const metadata: Metadata = { title: "Lịch giao dịch" }

export default function Page() {
  return <CalendarPage />
}
