import { Suspense, type ReactNode } from "react"
import { AppShell } from "@/core/layouts/AppShell"
import { BrowserOnly } from "@/core/providers/BrowserOnly"

export default function MainLayout({ children }: { children: ReactNode }) {
  return (
    <BrowserOnly>
      <AppShell>
        {/* Các trang đọc bộ lọc trên địa chỉ bằng useSearchParams, Next bắt phải có Suspense bọc ngoài. */}
        <Suspense>{children}</Suspense>
      </AppShell>
    </BrowserOnly>
  )
}
