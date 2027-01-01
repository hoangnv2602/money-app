import { RecurringPage } from "@/modules/recurring"
import { pageTitle } from "@/shared/lib/serverLanguage"

export const generateMetadata = pageTitle("Giao dịch định kỳ", "Recurring transactions")

export default function Page() {
  return <RecurringPage />
}
