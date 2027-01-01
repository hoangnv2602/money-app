import { TransferButton } from "@/modules/transactions"
import { WalletsPage } from "@/modules/wallets"
import { pageTitle } from "@/shared/lib/serverLanguage"

export const generateMetadata = pageTitle("Ví", "Wallets")

export default function Page() {
  return <WalletsPage actions={<TransferButton />} />
}
