import type { Metadata } from "next"
import { ForgotPasswordPage } from "@/modules/auth"

export const metadata: Metadata = { title: "Quên mật khẩu" }

export default function Page() {
  return <ForgotPasswordPage />
}
