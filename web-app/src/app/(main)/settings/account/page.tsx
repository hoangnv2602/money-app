import { AccountPage } from "@/modules/auth"
import { pageTitle } from "@/shared/lib/serverLanguage"

export const generateMetadata = pageTitle("Tài khoản", "Account")

export default function Page() {
  return <AccountPage />
}
