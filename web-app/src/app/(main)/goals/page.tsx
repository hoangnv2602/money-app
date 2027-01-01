import { GoalsPage } from "@/modules/wallets"
import { pageTitle } from "@/shared/lib/serverLanguage"

export const generateMetadata = pageTitle("Mục tiêu tiết kiệm", "Savings goals")

export default function Page() {
  return <GoalsPage />
}
