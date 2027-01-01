import { LoginPage } from "@/modules/auth"
import { pageTitle } from "@/shared/lib/serverLanguage"

export const generateMetadata = pageTitle("Đăng nhập", "Log in")

export default function Page() {
  return <LoginPage />
}
