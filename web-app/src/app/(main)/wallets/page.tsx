import type { Metadata } from "next"
import { WalletsPage } from "@/modules/wallets"

export const metadata: Metadata = { title: "Ví" }

export default function Page() {
  return <WalletsPage />
}
