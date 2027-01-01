import { ExportPage } from "@/modules/data-files"
import { pageTitle } from "@/shared/lib/serverLanguage"

export const generateMetadata = pageTitle("Xuất giao dịch", "Export transactions")

export default function Page() {
  return <ExportPage />
}
