import { Suspense, type ReactNode } from "react"
import { AppShell } from "@/core/layouts/AppShell"

export default function MainLayout({ children }: { children: ReactNode }) {
  return (
    <AppShell>
      {/* Các trang đọc bộ lọc trên địa chỉ bằng useSearchParams, Next bắt phải có Suspense bọc ngoài. */}
      <Suspense>{children}</Suspense>
    </AppShell>
  )
}
