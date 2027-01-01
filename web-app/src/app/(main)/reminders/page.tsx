import type { Metadata } from "next"
import { RemindersPage } from "@/modules/reminders"

export const metadata: Metadata = { title: "Nhắc nhở" }

export default function Page() {
  return <RemindersPage />
}
