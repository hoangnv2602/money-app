import { t } from "@/shared/lib/i18n"
import { Button } from "@/shared/ui/button"
import { PAGE_SIZE } from "./transactions.api"

export function Pager({ page, total, onChange }: { page: number; total: number; onChange: (page: number) => void }) {
  if (total <= PAGE_SIZE) return null
  return (
    <nav aria-label={t("Phân trang", "Pages")} className="mt-4 flex items-center justify-between text-sm">
      <Button variant="outline" disabled={page <= 1} onClick={() => onChange(page - 1)}>
        {t("Mới hơn", "Newer")}
      </Button>
      <span className="text-muted">
        {t("Trang", "Page")} {page}/{Math.ceil(total / PAGE_SIZE)}
      </span>
      <Button variant="outline" disabled={page * PAGE_SIZE >= total} onClick={() => onChange(page + 1)}>
        {t("Cũ hơn", "Older")}
      </Button>
    </nav>
  )
}
