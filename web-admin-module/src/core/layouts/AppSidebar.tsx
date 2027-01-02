"use client"

import { useState, useRef } from "react"
import { createPortal } from "react-dom"
import Link from "next/link"
import { usePathname } from "next/navigation"
import { cn } from "@/shared/utils"
import { usePendingTransfers } from "@/modules/payments/hooks"
import { NAV_ITEMS, type NavItem } from "@/configs/constants"
import { navItemsFor } from "@/core/navigation"
import { authStore } from "@/modules/auth/store"
import { Sidebar, SidebarContent, SidebarGroup, SidebarGroupContent, SidebarGroupLabel, SidebarHeader, SidebarMenu, SidebarMenuButton, SidebarMenuItem, useSidebar } from "@/shared/ui/sidebar"
import { APP_NAME } from "@/configs/constants"
import { ChevronDown, LayoutDashboard, Users, Folder, Wallet, Shield, type LucideIcon } from "lucide-react"

const ICON_MAP: Record<string, LucideIcon> = {
  LayoutDashboard,
  Users,
  Folder,
  Wallet,
  Shield,
}

/** Titles of the nav group that owns the current route, or [] when the route is top level. */
function activeParentOf(pathname: string): string[] {
  const parent = NAV_ITEMS.find((item) =>
    item.children?.some((child) => child.href === pathname)
  )
  return parent ? [parent.title] : []
}

export function AppSidebar() {
  const pathname = usePathname()
  const { state } = useSidebar()
  const [expandedItems, setExpandedItems] = useState<string[]>(() => activeParentOf(pathname))
  const [hoveredItem, setHoveredItem] = useState<string | null>(null)
  const [hoveredRect, setHoveredRect] = useState<DOMRect | null>(null)
  const hoverTimeoutRef = useRef<number | null>(null)

  const isCollapsed = state === "collapsed"
  const badges: Record<string, number> = { "/payments": usePendingTransfers() }

  // Derived state adjusted during render instead of in an effect: syncing state
  // from props/state inside useEffect costs an extra render pass.
  const [lastPathname, setLastPathname] = useState(pathname)
  const [wasCollapsed, setWasCollapsed] = useState(isCollapsed)

  if (isCollapsed !== wasCollapsed) {
    setWasCollapsed(isCollapsed)
    if (isCollapsed) {
      setExpandedItems([])
      setHoveredItem(null)
      setHoveredRect(null)
    }
  }

  if (pathname !== lastPathname) {
    setLastPathname(pathname)
    if (!isCollapsed) {
      const activeParent = activeParentOf(pathname)
      if (activeParent.length > 0) {
        setExpandedItems(activeParent)
      }
    }
  }

  const clearHoverTimeout = () => {
    if (hoverTimeoutRef.current !== null) {
      window.clearTimeout(hoverTimeoutRef.current)
      hoverTimeoutRef.current = null
    }
  }

  const scheduleClearHover = () => {
    clearHoverTimeout()
    hoverTimeoutRef.current = window.setTimeout(() => {
      setHoveredItem(null)
      setHoveredRect(null)
    }, 120)
  }

  const toggleExpand = (title: string) => {
    if (isCollapsed) return
    setExpandedItems((prev) => (prev.includes(title) ? [] : [title]))
  }

  const isActive = (href: string) => pathname === href
  const isParentActive = (item: NavItem) => {
    if (!item.children) return false
    return item.children.some((child) => pathname === child.href)
  }

  return (
    <Sidebar collapsible="icon">
      <SidebarHeader>
        <div className="px-4 py-2">
          <h1 className={cn("text-lg font-bold truncate text-primary", isCollapsed && "hidden")}>{APP_NAME}</h1>
        </div>
      </SidebarHeader>
      <SidebarContent>
        <SidebarGroup>
          <SidebarGroupLabel className={cn(isCollapsed && "hidden")}>Điều hướng</SidebarGroupLabel>
          <SidebarGroupContent>
            <SidebarMenu>
              {navItemsFor(authStore.user).map((item) => {
                const hasChildren = item.children && item.children.length > 0
                const isExpanded = !isCollapsed && expandedItems.includes(item.title)
                const parentActive = isParentActive(item)
                const Icon = item.icon ? ICON_MAP[item.icon] : null

                if (hasChildren) {
                  return (
                    <SidebarMenuItem key={item.title} className="relative">
                      <SidebarMenuButton
                        className={cn(
                          "h-11 rounded-xl gap-3 px-3 py-2.5 cursor-pointer",
                          parentActive && "font-medium text-primary hover:text-primary",
                          isCollapsed && "justify-center px-0"
                        )}
                        onClick={() => toggleExpand(item.title)}
                        onMouseEnter={(event) => {
                          if (!isCollapsed) return
                          clearHoverTimeout()
                          setHoveredItem(item.title)
                          setHoveredRect(event.currentTarget.getBoundingClientRect())
                        }}
                        onMouseLeave={() => {
                          if (!isCollapsed) return
                          scheduleClearHover()
                        }}
                      >
                        <div className={cn("flex items-center gap-3 w-full", isCollapsed && "justify-center")}>
                          {Icon && <Icon className="h-5 w-5 shrink-0" />}
                          {!isCollapsed && <span className="flex-1">{item.title}</span>}
                          {/* Nhóm đang gập thì con số bên trong bị khuất. */}
                          {!isExpanded && item.children!.some((child) => badges[child.href] > 0) && (
                            <span className="size-2 shrink-0 rounded-full bg-primary" />
                          )}
                          {!isCollapsed && (
                            <ChevronDown
                              className={cn("h-4 w-4 transition-transform shrink-0", isExpanded && "rotate-180")}
                            />
                          )}
                        </div>
                      </SidebarMenuButton>

                      {/* Inline dropdown when collapsed and hovered */}
                      {isCollapsed && hoveredItem === item.title && hoveredRect && typeof document !== "undefined"
                        ? createPortal(
                            <div
                              className="z-[800] w-48 rounded-xl border bg-popover p-1 shadow-lg"
                              style={{
                                position: "fixed",
                                left: hoveredRect.right + 4,
                                top: hoveredRect.top + hoveredRect.height / 2,
                                transform: "translateY(-50%)",
                              }}
                              onMouseEnter={() => {
                                clearHoverTimeout()
                                setHoveredItem(item.title)
                              }}
                              onMouseLeave={() => scheduleClearHover()}
                            >
                              <div className="px-2 py-1.5 text-xs font-semibold text-foreground border-b mb-1">
                                {item.title}
                              </div>
                              {item.children!.map((child) => (
                                <Link
                                  key={child.href}
                                  href={child.href}
                                  className={cn(
                                    "flex items-center gap-2 rounded-sm px-3 py-2 text-sm hover:bg-sidebar-accent",
                                    isActive(child.href) && "bg-primary/10 font-medium text-primary"
                                  )}
                                >
                                  {child.title}
                                </Link>
                              ))}
                            </div>,
                            document.body
                          )
                        : null}

                      {/* When expanded, inline children */}
                      {!isCollapsed && isExpanded && (
                        <ul className="ml-4 mt-1 space-y-1 border-l border-sidebar-border pl-3">
                          {item.children!.map((child) => (
                            <li key={child.href}>
                              <SidebarMenuButton
                                className={cn(
                                  "h-9 rounded-lg gap-3 px-3 py-2 text-sm transition-colors hover:bg-sidebar-accent w-full",
                                  isActive(child.href) && "bg-primary/10 font-medium text-primary hover:bg-primary/10 hover:text-primary"
                                )}
                              >
                                <Link href={child.href} className="flex items-center gap-3 w-full">
                                  {child.title}
                                  {badges[child.href] > 0 && (
                                  <span
                                    aria-label={`${badges[child.href]} đơn chờ xác nhận`}
                                    className="ml-auto rounded-full bg-primary px-1.5 text-[11px] font-medium text-primary-foreground"
                                  >
                                    {badges[child.href]}
                                  </span>
                                  )}
                                </Link>
                              </SidebarMenuButton>
                            </li>
                          ))}
                        </ul>
                      )}
                    </SidebarMenuItem>
                  )
                }

                return (
                  <SidebarMenuItem key={item.href}>
                    <SidebarMenuButton
                      className={cn(
                        "h-11 rounded-xl gap-3 px-3 py-2.5 transition-colors hover:bg-sidebar-accent",
                        isActive(item.href!) && "bg-primary/10 font-medium text-primary hover:bg-primary/10 hover:text-primary",
                        isCollapsed && "justify-center px-0"
                      )}
                    >
                      <Link href={item.href!} className={cn("flex items-center gap-3 w-full", isCollapsed && "justify-center")}>
                        {Icon && <Icon className="h-5 w-5 shrink-0" />}
                        {!isCollapsed && <span>{item.title}</span>}
                      </Link>
                    </SidebarMenuButton>
                  </SidebarMenuItem>
                )
              })}
            </SidebarMenu>
          </SidebarGroupContent>
        </SidebarGroup>
      </SidebarContent>
    </Sidebar>
  )
}