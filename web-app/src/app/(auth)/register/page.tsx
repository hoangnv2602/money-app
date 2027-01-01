import { RegisterPage } from "@/modules/auth"
import { pageTitle } from "@/shared/lib/serverLanguage"

export const generateMetadata = pageTitle("Tạo tài khoản", "Create account")

export default function Page() {
  return <RegisterPage />
}
