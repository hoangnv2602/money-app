import type { Metadata } from "next"
import { RegisterPage } from "@/modules/auth"

export const metadata: Metadata = { title: "Tạo tài khoản" }

export default function Page() {
  return <RegisterPage />
}
