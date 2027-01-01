import { BudgetsPage } from "@/modules/budgets"
import { pageTitle } from "@/shared/lib/serverLanguage"

export const generateMetadata = pageTitle("Ngân sách", "Budget")

export default function Page() {
  return <BudgetsPage />
}
