import { ImportPage } from "@/modules/data-files"
import { pageTitle } from "@/shared/lib/serverLanguage"

export const generateMetadata = pageTitle("Nhập từ file", "Import from a file")

export default function Page() {
  return <ImportPage />
}
