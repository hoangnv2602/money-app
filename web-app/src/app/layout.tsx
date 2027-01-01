import type { Metadata } from "next"
import localFont from "next/font/local"
import Script from "next/script"
import type { ReactNode } from "react"
import { APP_NAME } from "@/configs/constants"
import { Providers } from "@/core/providers/Providers"
import { isRightToLeft } from "@/shared/lib/i18n"
import { serverLanguage, serverText } from "@/shared/lib/serverLanguage"
import "@/styles/globals.css"

const roboto = localFont({
  variable: "--font-roboto",
  src: [
    { path: "../fonts/Roboto-Regular.ttf", weight: "400" },
    { path: "../fonts/Roboto-Medium.ttf", weight: "500" },
    { path: "../fonts/Roboto-Bold.ttf", weight: "700" },
  ],
})

export async function generateMetadata(): Promise<Metadata> {
  return {
    title: { default: APP_NAME, template: `%s | ${APP_NAME}` },
    description: await serverText("Quản lý chi tiêu cá nhân", "Personal finance manager"),
  }
}

export default async function RootLayout({ children }: { children: ReactNode }) {
  const language = await serverLanguage()
  return (
    <html lang={language} dir={isRightToLeft(language) ? "rtl" : "ltr"} suppressHydrationWarning className={`${roboto.variable} antialiased`}>
      <body>
        {language !== "vi" && language !== "en" && <Script src={`/messages/${language}`} strategy="beforeInteractive" />}
        <Providers>{children}</Providers>
      </body>
    </html>
  )
}
