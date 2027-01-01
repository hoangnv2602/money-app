import { TransactionsPage } from "@/modules/transactions"
import { pageTitle } from "@/shared/lib/serverLanguage"

export const generateMetadata = pageTitle("Sổ giao dịch", "Transactions")

export default function Page() {
  return <TransactionsPage />
}
