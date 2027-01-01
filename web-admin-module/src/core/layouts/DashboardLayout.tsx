"use client"

import { ReactNode, useEffect, useCallback, useSyncExternalStore } from "react"
import { useRouter } from "next/navigation"
import { AppSidebar } from "./AppSidebar"
import { SidebarProvider, SidebarTrigger } from "@/shared/ui/sidebar"
import {
  DropdownMenu,
  DropdownMenuContent,
  DropdownMenuItem,
  DropdownMenuSeparator,
  DropdownMenuTrigger,
} from "@/shared/ui/dropdown-menu"
import { Avatar, AvatarFallback } from "@/shared/ui/avatar"
import { Settings, LogOut, User } from "lucide-react"
import { authStore } from "@/modules/auth/store"
import { NotificationBell } from "@/shared/notifications"

function DashboardContent({ children }: { children: ReactNode }) {
  const router = useRouter()

  // "pending" on the server, resolved from localStorage on the client
  const authStatus = useSyncExternalStore(
    authStore.subscribe,
    authStore.getStatus,
    () => "pending" as const
  )

  useEffect(() => {
    if (authStatus === "anonymous") {
      router.replace("/login")
    }
  }, [authStatus, router])

  const logout = useCallback(() => {
    authStore.logout()
    router.replace("/login")
  }, [router])

  if (authStatus !== "authed") {
    return (
      <div className="flex items-center justify-center min-h-screen">
        <div className="animate-spin rounded-full h-12 w-12 border-b-2 border-primary"></div>
      </div>
    )
  }

  const user = authStore.user
  if (!user) {
    return null
  }

  const getInitials = (name: string) => {
    return name
      .split(" ")
      .map((n) => n[0])
      .join("")
      .toUpperCase()
      .slice(0, 2)
  }

  return (
    <SidebarProvider>
      <div className="flex min-h-screen w-full">
        <AppSidebar />
        <main className="flex-1 flex flex-col min-w-0">
          <header className="h-14 border-b bg-card flex items-center px-4 gap-4">
            <SidebarTrigger />
            <div className="flex-1 min-w-0" />

            <NotificationBell />

            <DropdownMenu>
              <DropdownMenuTrigger className="flex items-center gap-2 px-2 py-1.5 rounded-xl hover:bg-accent cursor-pointer">
                <Avatar className="size-8">
                  <AvatarFallback className="bg-primary/10 text-xs font-bold text-primary">
                    {getInitials(user.fullName || user.email || "A")}
                  </AvatarFallback>
                </Avatar>
                <div className="hidden sm:flex flex-col items-start">
                  <span className="text-sm font-medium truncate max-w-[120px]">{user.fullName || "Quản trị"}</span>
                  <span className="text-xs text-muted-foreground truncate max-w-[150px]">{user.email}</span>
                </div>
              </DropdownMenuTrigger>
              <DropdownMenuContent align="end" className="w-56">
                <div className="flex items-center gap-3 px-2 py-1.5">
                  <Avatar className="size-8">
                    <AvatarFallback className="bg-primary/10 text-xs font-bold text-primary">
                      {getInitials(user.fullName || user.email || "A")}
                    </AvatarFallback>
                  </Avatar>
                  <div className="flex flex-col min-w-0">
                    <span className="text-sm font-medium truncate">{user.fullName || "Quản trị"}</span>
                    <span className="text-xs text-muted-foreground truncate">{user.email}</span>
                  </div>
                </div>
                <DropdownMenuSeparator />
                <DropdownMenuItem onClick={() => router.push("/profile")}>
                  <User className="mr-2 h-4 w-4" />
                  Hồ sơ
                </DropdownMenuItem>
                <DropdownMenuItem onClick={() => router.push("/settings")}>
                  <Settings className="mr-2 h-4 w-4" />
                  Cài đặt
                </DropdownMenuItem>
                <DropdownMenuSeparator />
                <DropdownMenuItem className="text-destructive focus:text-destructive" onClick={logout}>
                  <LogOut className="mr-2 h-4 w-4" />
                  Đăng xuất
                </DropdownMenuItem>
              </DropdownMenuContent>
            </DropdownMenu>
          </header>
          <div className="flex-1 p-4 md:p-6 overflow-hidden">{children}</div>
        </main>
      </div>
    </SidebarProvider>
  )
}

export default function DashboardLayout({ children }: { children: ReactNode }) {
  return <DashboardContent>{children}</DashboardContent>
}