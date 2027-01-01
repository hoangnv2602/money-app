import { ArrowLeft } from "lucide-react"
import Link from "next/link"
import { t } from "@/shared/lib/i18n"

export const BackToLedger = ({ query = "" }: { query?: string }) => (
  <Link href={`/transactions${query}`} className="mb-3 inline-flex items-center gap-1.5 text-sm text-muted hover:text-foreground">
    <ArrowLeft className="size-4" />{t(" Sổ giao dịch", " Transactions")}
  </Link>
)
