"use client";

import { useState, useRef, useEffect } from "react";
import Link from "next/link";
import { useRouter } from "next/navigation";
import { Banknote, Bell, BellRing, Check, Trash2, User } from "lucide-react";
import { toast } from "sonner";
import { cn } from "@/shared/utils";
import { useNotifications } from "@/shared/notifications";
import type { NotificationItem } from "@/shared/notifications/notification.types";
import { format, isToday, isYesterday } from "date-fns";
import { vi } from "date-fns/locale";

function formatNotificationDate(date: Date): string {
  if (isToday(date)) {
    return `Hôm nay, ${format(date, "HH:mm")}`;
  }
  if (isYesterday(date)) {
    return `Hôm qua, ${format(date, "HH:mm")}`;
  }
  return format(date, "dd/MM/yyyy, HH:mm", { locale: vi });
}

interface NotificationBellProps {
  className?: string;
}

export function NotificationBell({ className }: NotificationBellProps) {
  const router = useRouter();
  const { items, unreadCount, markRead, markAllRead, clearAll } = useNotifications();
  const [open, setOpen] = useState(false);
  const dropdownRef = useRef<HTMLDivElement>(null);

  // Close dropdown when clicking outside
  useEffect(() => {
    const handleClickOutside = (event: MouseEvent) => {
      if (
        dropdownRef.current &&
        !dropdownRef.current.contains(event.target as Node)
      ) {
        setOpen(false);
      }
    };

    if (open) {
      document.addEventListener("mousedown", handleClickOutside);
    }
    return () => {
      document.removeEventListener("mousedown", handleClickOutside);
    };
  }, [open]);

  // Show toast when a new user registers (listen for changes in unreadCount)
  const prevUnreadRef = useRef(unreadCount);
  useEffect(() => {
    if (unreadCount > prevUnreadRef.current) {
      const latest = items.find((n) => !n.read);
      if (latest) {
        toast.success(latest.title, {
          description: latest.message,
          duration: 5000,
          action: latest.href
            ? {
                label: "Xem",
                onClick: () => {
                  router.push(latest.href!);
                  setOpen(false);
                },
              }
            : undefined,
        });
      }
    }
    prevUnreadRef.current = unreadCount;
  }, [unreadCount, items, router]);

  const handleNotificationClick = (item: NotificationItem) => {
    markRead(item.id);
    setOpen(false);
    // Thông báo lưu từ bản cũ chưa có href, và khi đó chỉ có loại khách mới đăng ký.
    router.push(item.href ?? "/customers");
  };

  return (
    <div className={cn("relative", className)} ref={dropdownRef}>
      {/* Bell Button */}
      <button
        onClick={() => setOpen((v) => !v)}
        className={cn(
          "relative flex h-9 w-9 items-center justify-center rounded-md transition-colors",
          open
            ? "bg-accent text-accent-foreground"
            : "text-muted-foreground hover:bg-accent hover:text-accent-foreground"
        )}
      >
        {unreadCount > 0 ? (
          <BellRing className="size-5" />
        ) : (
          <Bell className="size-5" />
        )}

        {/* Badge */}
        {unreadCount > 0 && (
          <span className="absolute -top-0.5 -right-0.5 flex h-5 min-w-5 items-center justify-center rounded-full bg-primary px-1 text-[10px] font-medium text-primary-foreground">
            {unreadCount > 99 ? "99+" : unreadCount}
          </span>
        )}
      </button>

      {/* Dropdown */}
      {open && (
        <div className="absolute right-0 top-full mt-2 w-80 rounded-2xl border bg-popover shadow-lg z-50">
          {/* Header */}
          <div className="flex items-center justify-between border-b px-4 py-3">
            <div>
              <p className="font-bold text-sm">Thông báo</p>
              {unreadCount > 0 && (
                <p className="text-xs text-muted-foreground">
                  {unreadCount} chưa đọc
                </p>
              )}
            </div>
            <div className="flex items-center gap-1">
              {unreadCount > 0 && (
                <button
                  onClick={markAllRead}
                  className="flex h-7 w-7 items-center justify-center rounded-md text-muted-foreground hover:bg-accent hover:text-accent-foreground"
                  title="Đánh dấu tất cả đã đọc"
                >
                  <Check className="size-3.5" />
                </button>
              )}
              <button
                onClick={clearAll}
                className="flex h-7 w-7 items-center justify-center rounded-md text-muted-foreground hover:bg-accent hover:text-accent-foreground"
                title="Xóa tất cả"
              >
                <Trash2 className="size-3.5" />
              </button>
            </div>
          </div>

          {/* Notification List */}
          <div className="max-h-80 overflow-y-auto">
            {items.length === 0 ? (
              <div className="flex flex-col items-center justify-center py-10 text-muted-foreground">
                <Bell className="size-10 mb-2 opacity-20" />
                <p className="text-sm">Không có thông báo</p>
              </div>
            ) : (
              <ul>
                {items.map((item) => (
                  <li key={item.id}>
                    <button
                      onClick={() => handleNotificationClick(item)}
                      className={cn(
                        "flex w-full items-start gap-3 px-4 py-3 text-left transition-colors hover:bg-accent/50",
                        !item.read && "bg-accent/30",
                        !item.read &&
                          "border-l-2 border-primary -ml-[2px] pl-[18px]"
                      )}
                    >
                      <div
                        className={cn(
                          "mt-0.5 flex h-8 w-8 shrink-0 items-center justify-center rounded-full",
                          item.type === "new_user_registered"
                            ? "bg-success/10 text-success"
                            : "bg-warning/10 text-warning"
                        )}
                      >
                        {item.type === "transfer_reported" ? <Banknote className="size-4" /> : <User className="size-4" />}
                      </div>
                      <div className="flex-1 min-w-0">
                        <p
                          className={cn(
                            "text-sm leading-snug",
                            !item.read ? "font-medium" : "font-normal"
                          )}
                        >
                          {item.title}
                        </p>
                        <p className="text-xs text-muted-foreground mt-0.5 line-clamp-2">
                          {item.message}
                        </p>
                        <p className="text-[11px] text-muted-foreground/70 mt-1">
                          {formatNotificationDate(item.createdAt)}
                        </p>
                      </div>
                      {!item.read && (
                        <span className="mt-1 h-2 w-2 shrink-0 rounded-full bg-primary" />
                      )}
                    </button>
                  </li>
                ))}
              </ul>
            )}
          </div>

          {/* Footer */}
          {items.length > 0 && (
            <div className="border-t px-4 py-2">
              <Link
                href="/customers"
                onClick={() => setOpen(false)}
                className="block text-center text-sm text-primary hover:underline"
              >
                Xem tất cả khách hàng
              </Link>
            </div>
          )}
        </div>
      )}
    </div>
  );
}