import { ArrowLeft } from "lucide-react"
import Link from "next/link"

export const BackToSettings = () => (
  <Link href="/settings" className="mb-3 inline-flex items-center gap-1.5 text-sm text-muted hover:text-foreground">
    <ArrowLeft className="size-4" /> Cài đặt
  </Link>
)
