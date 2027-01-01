import { SearchPage } from "@/modules/transactions"
import { pageTitle } from "@/shared/lib/serverLanguage"

export const generateMetadata = pageTitle("Tìm giao dịch", "Search transactions")

export default function Page() {
  return <SearchPage />
}
