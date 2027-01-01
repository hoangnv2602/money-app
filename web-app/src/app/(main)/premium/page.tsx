import { PremiumPage } from "@/modules/premium"
import { pageTitle } from "@/shared/lib/serverLanguage"

export const generateMetadata = pageTitle("Gói Premium", "Premium plan")

export default function Page() {
  return <PremiumPage />
}
