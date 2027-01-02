import { AppIcon, type AppIconName } from "@/modules/categories"
import type { Wallet } from "./wallets.api"

/** Theo thứ tự của `WalletType`, đánh số từ 1: tiền mặt, ngân hàng, ví điện tử, tiết kiệm, thẻ tín dụng. */
const icons: AppIconName[] = ["cash", "bank", "eWallet", "savings", "creditCard"]

/** Hình theo loại ví, nền theo màu người dùng chọn cho ví. */
export const WalletIcon = ({ wallet, className }: { wallet: Wallet; className?: string }) => (
  <AppIcon name={icons[wallet.walletType - 1] ?? "wallet"} color={wallet.color} className={className} />
)
