import type { Metadata } from "next"
import { PremiumPage } from "@/modules/premium"

export const metadata: Metadata = { title: "Gói Premium" }

export default function Page() {
  return <PremiumPage />
}
