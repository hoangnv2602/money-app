import type { Metadata } from "next"
import { EventsPage } from "@/modules/events"

export const metadata: Metadata = { title: "Sự kiện" }

export default function Page() {
  return <EventsPage />
}
