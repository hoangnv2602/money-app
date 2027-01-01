import { BillsPage } from "@/modules/recurring"
import { pageTitle } from "@/shared/lib/serverLanguage"

export const generateMetadata = pageTitle("Hoá đơn", "Bills")

export default function Page() {
  return <BillsPage />
}
