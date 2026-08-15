import type { Metadata } from "next"
import "@/styles/globals.css"
import { Toaster } from "@/shared/ui/sonner"

export const metadata: Metadata = {
  title: "Supper App Admin",
  description: "Admin dashboard for Supper App",
}

export default function AuthLayout({
  children,
}: Readonly<{
  children: React.ReactNode
}>) {
  return children
}
