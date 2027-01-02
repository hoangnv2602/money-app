import { NotificationsPage } from "@/modules/notifications"
import { pageTitle } from "@/shared/lib/serverLanguage"

export const generateMetadata = pageTitle("Thông báo", "Notifications")

export default function Page() {
  return <NotificationsPage />
}
