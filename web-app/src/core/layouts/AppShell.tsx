"use client"

import { Bell, CalendarClock, ChartColumn, ChartPie, Crown, HandCoins, Landmark, LayoutDashboard, LogOut, Luggage, Menu, Moon, Plus, ReceiptText, Repeat, Settings, Sparkles, Sun, Tags, Target, WalletMinimal } from "lucide-react"
import { useTheme } from "next-themes"
import Link from "next/link"
import { usePathname, useRouter } from "next/navigation"
import { useEffect, type ReactNode } from "react"
import { APP_NAME } from "@/configs/constants"
import { useAssistantStatus } from "@/modules/assistant"
import { useLogout } from "@/modules/auth"
import { TransactionDialogProvider, useTransactionDialog } from "@/modules/transactions"
import { useAuthStatus, useSessionUser } from "@/shared/lib/session"
import { Button } from "@/shared/ui/button"
import { OptionMenu } from "@/shared/ui/menu"
import { cn } from "@/shared/utils/cn"

const NAV = [
  { href: "/overview", label: "Tổng quan", icon: LayoutDashboard },
  { href: "/transactions", label: "Sổ giao dịch", icon: ReceiptText },
  { href: "/budgets", label: "Ngân sách", icon: ChartPie },
  { href: "/wallets", label: "Ví", icon: WalletMinimal },
]

/** Thanh dưới của màn hẹp chỉ đủ chỗ cho bốn mục, nên các mục này nằm trong nút menu ở thanh trên. */
const MORE = [
  { href: "/reports", label: "Báo cáo", icon: ChartColumn },
  { href: "/assistant", label: "Trợ lý AI", icon: Sparkles },
  { href: "/bank", label: "Từ ngân hàng", icon: Landmark },
  { href: "/bills", label: "Hoá đơn", icon: CalendarClock },
  { href: "/recurring", label: "Định kỳ", icon: Repeat },
  { href: "/debts", label: "Sổ nợ", icon: HandCoins },
  { href: "/goals", label: "Mục tiêu", icon: Target },
  { href: "/events", label: "Sự kiện", icon: Luggage },
  { href: "/reminders", label: "Nhắc nhở", icon: Bell },
  { href: "/categories", label: "Danh mục", icon: Tags },
  { href: "/premium", label: "Gói Premium", icon: Crown },
  { href: "/settings", label: "Cài đặt", icon: Settings },
]

/** Máy chủ chưa bật AI thì không hiện lối vào trợ lý. */
function useMore() {
  const available = useAssistantStatus().data?.isAvailable
  return available ? MORE : MORE.filter(({ href }) => href !== "/assistant")
}

function ThemeButton() {
  const { resolvedTheme, setTheme } = useTheme()
  // Hai icon ẩn hiện bằng CSS: lúc dựng ở server chưa biết giao diện nào nên không chọn bằng JS được.
  return (
    <Button variant="ghost" className="px-3" aria-label="Đổi giao diện sáng tối" onClick={() => setTheme(resolvedTheme === "dark" ? "light" : "dark")}>
      <Moon className="dark:hidden" />
      <Sun className="hidden dark:block" />
    </Button>
  )
}

function LogoutButton() {
  const logout = useLogout()
  return (
    <Button variant="ghost" className="px-3" aria-label="Đăng xuất" onClick={() => void logout()}>
      <LogOut />
    </Button>
  )
}

function Sidebar() {
  const more = useMore()
  const pathname = usePathname()
  const user = useSessionUser()
  const { openNew } = useTransactionDialog()

  return (
    <aside className="sticky top-0 hidden h-dvh w-60 shrink-0 flex-col border-r bg-card p-4 lg:flex">
      <p className="px-3 py-2 text-lg font-bold text-primary">{APP_NAME}</p>
      <Button className="my-4" onClick={() => openNew()}>
        <Plus /> Thêm giao dịch
      </Button>
      <nav aria-label="Menu chính" className="-mx-1 flex flex-1 flex-col gap-1 overflow-y-auto px-1">
        {[...NAV, ...more].map(({ href, label, icon: Icon }) => {
          const active = pathname.startsWith(href)
          return (
            <Link
              key={href}
              href={href}
              aria-current={active ? "page" : undefined}
              className={cn(
                "flex items-center gap-3 rounded-xl px-3 py-2.5 text-sm font-medium",
                active ? "bg-primary/10 text-primary" : "text-muted hover:bg-subtle",
              )}
            >
              <Icon className="size-5" /> {label}
            </Link>
          )
        })}
      </nav>
      <div className="flex items-center border-t pt-4">
        <div className="min-w-0 flex-1 px-1">
          <p className="truncate text-sm font-medium">{user?.fullName}</p>
          <p className="truncate text-xs text-muted">{user?.email}</p>
        </div>
        <ThemeButton />
        <LogoutButton />
      </div>
    </aside>
  )
}

/** Màn hình hẹp: menu xuống dưới như app, nút thêm ở giữa. */
function MobileBars() {
  const more = useMore()
  const pathname = usePathname()
  const router = useRouter()
  const { openNew } = useTransactionDialog()
  const item = ({ href, label, icon: Icon }: (typeof NAV)[number]) => (
    <Link
      key={href}
      href={href}
      aria-current={pathname.startsWith(href) ? "page" : undefined}
      className={cn("flex flex-1 flex-col items-center gap-0.5 py-2 text-[11px]", pathname.startsWith(href) ? "font-bold text-primary" : "text-muted")}
    >
      <Icon className="size-5" /> {label}
    </Link>
  )
  return (
    <>
      <header className="flex items-center justify-between border-b bg-card px-4 py-2 lg:hidden">
        <span className="font-bold text-primary">{APP_NAME}</span>
        <span className="flex items-center">
          <ThemeButton />
          <LogoutButton />
          <OptionMenu
            label="Các mục khác"
            trigger={<Menu className="size-5" />}
            options={more.map(({ href, label, icon: Icon }) => ({ label, icon: <Icon />, onSelect: () => router.push(href) }))}
          />
        </span>
      </header>
      <nav aria-label="Menu chính" className="fixed inset-x-0 bottom-0 z-30 flex items-center border-t bg-card pb-[env(safe-area-inset-bottom)] lg:hidden">
        {NAV.slice(0, 2).map(item)}
        <Button className="mx-1 size-12 rounded-full p-0" aria-label="Thêm giao dịch" onClick={() => openNew()}>
          <Plus className="size-5!" />
        </Button>
        {NAV.slice(2).map(item)}
      </nav>
    </>
  )
}

export function AppShell({ children }: { children: ReactNode }) {
  const status = useAuthStatus()
  const router = useRouter()

  useEffect(() => {
    if (status === "anonymous") router.replace("/login")
  }, [status, router])

  // Chưa chắc đã đăng nhập thì chưa dựng gì: dựng là gọi API và loé lên một màn toàn lỗi.
  if (status !== "authed") return null

  return (
    <TransactionDialogProvider>
      <div className="lg:flex">
        <Sidebar />
        <MobileBars />
        <main className="mx-auto w-full max-w-7xl min-w-0 flex-1 p-4 pb-28 sm:p-6 sm:pb-28 lg:p-8">{children}</main>
      </div>
    </TransactionDialogProvider>
  )
}
