import { OverviewPage } from "@/modules/overview"
import { pageTitle } from "@/shared/lib/serverLanguage"

export const generateMetadata = pageTitle("Tổng quan", "Overview")

export default function Page() {
  return <OverviewPage />
}
