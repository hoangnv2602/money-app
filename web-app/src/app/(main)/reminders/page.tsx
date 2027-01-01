import { RemindersPage } from "@/modules/reminders"
import { pageTitle } from "@/shared/lib/serverLanguage"

export const generateMetadata = pageTitle("Nhắc nhở", "Reminders")

export default function Page() {
  return <RemindersPage />
}
