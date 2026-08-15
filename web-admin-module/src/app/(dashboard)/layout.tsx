import { DashboardLayout } from "@/core/layouts"

export default function DashboardLayoutRoute({
  children,
}: {
  children: React.ReactNode
}) {
  return <DashboardLayout>{children}</DashboardLayout>
}