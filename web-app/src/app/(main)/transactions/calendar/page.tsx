import { CalendarPage } from "@/modules/transactions"
import { pageTitle } from "@/shared/lib/serverLanguage"

export const generateMetadata = pageTitle("Lịch giao dịch", "Transaction calendar")

export default function Page() {
  return <CalendarPage />
}
