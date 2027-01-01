import { DebtPersonPage } from "@/modules/debts"
import { pageTitle } from "@/shared/lib/serverLanguage"

export const generateMetadata = pageTitle("Sổ nợ", "Debt book")

export default function Page() {
  return <DebtPersonPage />
}
