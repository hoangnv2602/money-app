import { EventsPage } from "@/modules/events"
import { pageTitle } from "@/shared/lib/serverLanguage"

export const generateMetadata = pageTitle("Sự kiện", "Events")

export default function Page() {
  return <EventsPage />
}
