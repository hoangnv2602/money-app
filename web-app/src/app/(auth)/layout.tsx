import type { ReactNode } from "react"
import { BrowserOnly } from "@/core/providers/BrowserOnly"

export default function AuthLayout({ children }: { children: ReactNode }) {
  return <BrowserOnly>{children}</BrowserOnly>
}
