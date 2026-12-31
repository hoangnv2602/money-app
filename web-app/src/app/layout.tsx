import type { Metadata } from "next"
import localFont from "next/font/local"
import type { ReactNode } from "react"
import { APP_NAME } from "@/configs/constants"
import { Providers } from "@/core/providers/Providers"
import "@/styles/globals.css"

const roboto = localFont({
  variable: "--font-roboto",
  src: [
    { path: "../fonts/Roboto-Regular.ttf", weight: "400" },
    { path: "../fonts/Roboto-Medium.ttf", weight: "500" },
    { path: "../fonts/Roboto-Bold.ttf", weight: "700" },
  ],
})

export const metadata: Metadata = {
  title: { default: APP_NAME, template: `%s | ${APP_NAME}` },
  description: "Quản lý chi tiêu cá nhân",
}

export default function RootLayout({ children }: { children: ReactNode }) {
  return (
    <html lang="vi" suppressHydrationWarning className={`${roboto.variable} antialiased`}>
      <body>
        <Providers>{children}</Providers>
      </body>
    </html>
  )
}
