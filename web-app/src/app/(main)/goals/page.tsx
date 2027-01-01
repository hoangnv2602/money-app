import type { Metadata } from "next"
import { GoalsPage } from "@/modules/wallets"

export const metadata: Metadata = { title: "Mục tiêu tiết kiệm" }

export default function Page() {
  return <GoalsPage />
}
