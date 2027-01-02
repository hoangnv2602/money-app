import { appIcons, guessIcon, iconColor, IconArt, type AppIconName } from "@/modules/categories"
import { WalletType, type Wallet } from "./wallets.api"

/** Theo thứ tự của `WalletType`, đánh số từ 1: tiền mặt, ngân hàng, ví điện tử, tiết kiệm, thẻ tín dụng. */
const icons: AppIconName[] = ["cash", "bank", "eWallet", "savings", "creditCard"]

/**
 * Hình và màu nền để hiện ví, cùng luật với `walletLook` bên app: chưa chọn thì đoán theo tên, không đoán được thì theo loại ví.
 * Chỉ đoán cho tiền mặt và tiết kiệm: thẻ, ngân hàng và ví điện tử thì loại ví mới là thứ cần nhận ra.
 */
export function walletLook({ name, walletType, icon, color }: Pick<Wallet, "name" | "walletType" | "icon" | "color">) {
  const own = icon || (walletType === WalletType.Cash || walletType === WalletType.Savings ? guessIcon(name) : null)
  return own ? { icon: own, color: iconColor(own) } : { icon: appIcons[icons[walletType - 1] ?? "wallet"] as string, color }
}

export function WalletIcon({ wallet, className }: { wallet: Wallet; className?: string }) {
  const { icon, color } = walletLook(wallet)
  return <IconArt art={icon} color={color} className={className} />
}
