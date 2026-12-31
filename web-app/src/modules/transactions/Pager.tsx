import { Button } from "@/shared/ui/button"
import { PAGE_SIZE } from "./transactions.api"

export function Pager({ page, total, onChange }: { page: number; total: number; onChange: (page: number) => void }) {
  if (total <= PAGE_SIZE) return null
  return (
    <nav aria-label="Phân trang" className="mt-4 flex items-center justify-between text-sm">
      <Button variant="outline" disabled={page <= 1} onClick={() => onChange(page - 1)}>
        Mới hơn
      </Button>
      <span className="text-muted">
        Trang {page}/{Math.ceil(total / PAGE_SIZE)}
      </span>
      <Button variant="outline" disabled={page * PAGE_SIZE >= total} onClick={() => onChange(page + 1)}>
        Cũ hơn
      </Button>
    </nav>
  )
}
