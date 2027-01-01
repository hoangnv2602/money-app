import { ForgotPasswordPage } from "@/modules/auth"
import { pageTitle } from "@/shared/lib/serverLanguage"

export const generateMetadata = pageTitle("Quên mật khẩu", "Forgot password")

export default function Page() {
  return <ForgotPasswordPage />
}
