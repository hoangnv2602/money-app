import type { Metadata } from "next"
import { AccountPage } from "@/modules/auth"

export const metadata: Metadata = { title: "Tài khoản" }

export default function Page() {
  return <AccountPage />
}
