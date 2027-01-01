import { BankPage } from "@/modules/bank"
import { pageTitle } from "@/shared/lib/serverLanguage"

export const generateMetadata = pageTitle("Giao dịch từ ngân hàng", "Transactions from your bank")

export default function Page() {
  return <BankPage />
}
