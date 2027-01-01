import type { ReactNode } from "react"
import { errorMessage } from "@/shared/lib/http"
import { t } from "@/shared/lib/i18n"
import { cn } from "@/shared/utils/cn"
import { Button } from "@/shared/ui/button"

export const Card = ({ className, children }: { className?: string; children: ReactNode }) => (
  <section className={cn("min-w-0 rounded-2xl bg-card p-5 shadow-card", className)}>{children}</section>
)

/** Tiêu đề nằm ngoài thẻ, như các mục trên trang chủ của app. */
export const Section = ({ title, action, children }: { title: string; action?: ReactNode; children: ReactNode }) => (
  <section className="flex min-w-0 flex-col gap-2.5">
    <div className="flex items-center justify-between gap-3">
      <h2 className="font-bold">{title}</h2>
      {action}
    </div>
    {children}
  </section>
)

export const CardTitle = ({ children, action }: { children: ReactNode; action?: ReactNode }) => (
  <div className="mb-4 flex items-center justify-between gap-3">
    <h2 className="font-bold">{children}</h2>
    {action}
  </div>
)

export const Empty = ({ children, action }: { children: ReactNode; action?: ReactNode }) => (
  <div className="flex flex-col items-center gap-4 px-4 py-10 text-center text-sm text-muted">
    <p className="max-w-sm">{children}</p>
    {action}
  </div>
)

export function Skeleton({ rows = 4 }: { rows?: number }) {
  return (
    <div role="status" aria-label={t("Đang tải", "Loading")} className="flex flex-col gap-3">
      {Array.from({ length: rows }, (_, index) => (
        <div key={index} className="h-12 animate-pulse rounded-xl bg-subtle motion-reduce:animate-none" />
      ))}
    </div>
  )
}

/** Lỗi phải hiện thành lỗi. Để màn trống thì người dùng tưởng mất dữ liệu. */
export const LoadError = ({ error, onRetry }: { error: unknown; onRetry: () => void }) => (
  <Empty
    action={
      <Button variant="outline" onClick={onRetry}>
        {t("Thử lại", "Try again")}
      </Button>
    }
  >
    {errorMessage(error)}
  </Empty>
)

/** Chỉ báo lỗi khi chưa có gì để hiện: làm mới nền hỏng thì vẫn giữ số đang xem. */
export function QueryView<T>({
  query,
  rows,
  children,
}: {
  query: { data: T | undefined; error: unknown; refetch: () => unknown }
  rows?: number
  children: (data: T) => ReactNode
}) {
  if (query.data !== undefined) return <>{children(query.data)}</>
  if (query.error) return <LoadError error={query.error} onRetry={() => void query.refetch()} />
  return <Skeleton rows={rows} />
}

export function ProgressBar({ percent, color, label }: { percent: number; color: string; label: string }) {
  return (
    <div
      role="progressbar"
      aria-label={label}
      aria-valuenow={Math.round(percent)}
      aria-valuemin={0}
      aria-valuemax={100}
      className="h-2 overflow-hidden rounded-full bg-border"
    >
      <div
        className="h-full rounded-full"
        style={{ width: `${Math.min(100, Math.max(0, percent))}%`, backgroundColor: color }}
      />
    </div>
  )
}
