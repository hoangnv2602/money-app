"use client"

import { QueryClient, QueryClientProvider } from "@tanstack/react-query"
import { ThemeProvider } from "next-themes"
import { useState, useSyncExternalStore, type ReactNode } from "react"
import { Toaster } from "sonner"
import { ApiError } from "@/shared/lib/http"

const noSubscription = () => () => {}

export function Providers({ children }: { children: ReactNode }) {
  const [client] = useState(
    () =>
      new QueryClient({
        defaultOptions: {
          queries: {
            staleTime: 30_000,
            // Web chưa nhận thông báo đẩy, nên hỏi lại mỗi phút để thấy khoản vừa ghi trên điện thoại.
            refetchInterval: 60_000,
            // 4xx gửi lại cũng vẫn hỏng, chỉ làm người dùng chờ lâu hơn mới thấy lỗi.
            retry: (count, error) => count < 2 && !(error instanceof ApiError && error.status >= 400 && error.status < 500),
          },
        },
      }),
  )
  // Server không biết chữ trên trang phải là tiếng gì (xem `i18n.ts`), nên chờ trình duyệt rồi mới vẽ nội dung.
  const isBrowser = useSyncExternalStore(
    noSubscription,
    () => true,
    () => false,
  )
  return (
    <ThemeProvider attribute="class" defaultTheme="system" enableSystem>
      <QueryClientProvider client={client}>
        {isBrowser && children}
        <Toaster position="top-center" richColors />
      </QueryClientProvider>
    </ThemeProvider>
  )
}
