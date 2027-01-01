import { ReportsPage } from "@/modules/reports"
import { pageTitle } from "@/shared/lib/serverLanguage"

export const generateMetadata = pageTitle("Báo cáo", "Reports")

export default function Page() {
  return <ReportsPage />
}
