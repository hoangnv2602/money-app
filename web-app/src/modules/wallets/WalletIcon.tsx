import { Banknote, CreditCard, Landmark, PiggyBank, WalletMinimal } from "lucide-react"
import { cn } from "@/shared/utils/cn"
import type { Wallet } from "./wallets.api"

/** Theo thứ tự của `WalletType`, đánh số từ 1: tiền mặt, ngân hàng, ví điện tử, tiết kiệm, thẻ tín dụng. */
const icons = [Banknote, Landmark, WalletMinimal, PiggyBank, CreditCard]

/** `solid` là icon tròn nền đặc ở màn Ví của app; mặc định là ô vuông nền nhạt ở trang chủ. */
export function WalletIcon({ wallet, solid = false }: { wallet: Wallet; solid?: boolean }) {
  const Icon = icons[wallet.walletType - 1] ?? WalletMinimal
  return (
    <span
      aria-hidden
      className={cn("grid shrink-0 place-items-center", solid ? "size-11 rounded-full text-white" : "size-9 rounded-lg")}
      style={
        solid
          ? { backgroundColor: wallet.color }
          : { color: wallet.color, backgroundColor: `color-mix(in srgb, ${wallet.color} 12%, transparent)` }
      }
    >
      <Icon className="size-5" />
    </span>
  )
}
