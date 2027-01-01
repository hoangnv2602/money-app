import { useId, type ComponentProps, type ReactNode } from "react"
import { cn } from "@/shared/utils/cn"

export const controlClass =
  "h-11 w-full min-w-0 rounded-xl border bg-card px-3.5 text-sm outline-none transition focus:border-primary focus:ring-2 focus:ring-primary/20 disabled:opacity-60 aria-invalid:border-expense aria-invalid:ring-2 aria-invalid:ring-expense/20"

export const Input = ({ className, ...props }: ComponentProps<"input">) => (
  <input className={cn(controlClass, className)} {...props} />
)

export const IconInput = ({ icon, ...props }: ComponentProps<"input"> & { icon: ReactNode }) => (
  <span className="relative block text-muted [&>svg]:absolute [&>svg]:top-1/2 [&>svg]:start-3.5 [&>svg]:size-5 [&>svg]:-translate-y-1/2">
    <Input {...props} className="h-12 ps-11 text-foreground" />
    {icon}
  </span>
)

export const Select = ({ className, ...props }: ComponentProps<"select">) => (
  <select className={cn(controlClass, className)} {...props} />
)

interface ControlProps {
  id: string
  "aria-invalid": boolean
  "aria-describedby"?: string
}

/** Nhãn, ô nhập và dòng báo lỗi. Trình đọc màn hình phải nghe được lỗi khi đứng ở ô đó. */
export function Field({
  label,
  error,
  children,
}: {
  label: string
  error?: string
  children: (control: ControlProps) => ReactNode
}) {
  const id = useId()
  return (
    <div className="flex min-w-0 flex-col gap-1.5">
      <label htmlFor={id} className="text-xs text-muted">
        {label}
      </label>
      {children({ id, "aria-invalid": !!error, "aria-describedby": error ? `${id}-error` : undefined })}
      {error && (
        <p id={`${id}-error`} className="text-xs text-expense">
          {error}
        </p>
      )}
    </div>
  )
}
