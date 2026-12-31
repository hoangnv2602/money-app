import type { Metadata } from "next"
import { TransferButton } from "@/modules/transactions"
import { WalletsPage } from "@/modules/wallets"

export const metadata: Metadata = { title: "Ví" }

export default function Page() {
  return <WalletsPage actions={<TransferButton />} />
}
