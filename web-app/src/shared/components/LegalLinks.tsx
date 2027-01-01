import Link from "next/link"
import { t } from "@/shared/lib/i18n"
import { cn } from "@/shared/utils/cn"

/** Mở tab mới để không mất thứ đang nhập dở ở form đăng ký. */
export const LegalLinks = ({ className }: { className?: string }) => (
  <p className={cn("flex flex-wrap gap-x-4 gap-y-1 text-sm", className)}>
    <Link href="/terms" target="_blank" className="font-medium text-primary hover:underline">
      {t("Điều khoản sử dụng", "Terms of use")}
    </Link>
    <Link href="/privacy" target="_blank" className="font-medium text-primary hover:underline">
      {t("Chính sách bảo mật", "Privacy policy")}
    </Link>
  </p>
)
