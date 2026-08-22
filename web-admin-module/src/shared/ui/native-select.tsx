import * as React from "react"
import { cn } from "@/shared/utils"

/**
 * `<select>` gốc của trình duyệt, style khớp với `<Input>`.
 *
 * Ba form trước đây mỗi form tự viết một chuỗi class cho `<select>` thô: cái cao
 * `h-9`, cái `h-10`, ring lúc 1px lúc 2px, và không cái nào đổi màu khi nhập sai.
 *
 * Khác với `Select` ở `select.tsx` (Base UI, tự vẽ dropdown): dùng cái này khi cần
 * `register()` của react-hook-form trỏ thẳng vào element, hoặc khi chỉ có vài lựa chọn.
 */
function NativeSelect({ className, ...props }: React.ComponentProps<"select">) {
  return (
    <select
      data-slot="native-select"
      className={cn(
        "h-10 w-full min-w-0 rounded-lg border border-[var(--border)] bg-background px-3.5 py-2 text-base transition-all duration-200 outline-none focus-visible:border-[var(--ring)] focus-visible:ring-2 focus-visible:ring-[var(--ring)]/20 focus-visible:shadow-sm disabled:pointer-events-none disabled:cursor-not-allowed disabled:opacity-50 md:text-sm",
        "aria-invalid:border-destructive aria-invalid:ring-2 aria-invalid:ring-destructive/20 dark:aria-invalid:ring-destructive/40",
        "aria-invalid:focus-visible:border-destructive aria-invalid:focus-visible:ring-destructive/20",
        className
      )}
      {...props}
    />
  )
}

export { NativeSelect }
