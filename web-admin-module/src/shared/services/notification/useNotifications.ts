"use client";

import { useEffect, useState, useCallback, useRef } from "react";
import { notificationSignalR } from "./notification.signalr.service";
import { notificationStore } from "./notification.store";
import type { NotificationItem, NewUserRegisteredPayload } from "./notification.types";

/**
 * React hook for real-time notifications.
 * Manages SignalR lifecycle and notification state.
 *
 * Call `useNotifications()` once at the layout level (above all pages).
 */
export function useNotifications() {
  const [items, setItems] = useState<NotificationItem[]>(() => notificationStore.items);
  const [unreadCount, setUnreadCount] = useState(notificationStore.unreadCount);
  const [isConnected, setIsConnected] = useState(false);
  const mountedRef = useRef(true);

  useEffect(() => {
    mountedRef.current = true;

    // Sync initial state
    setItems([...notificationStore.items]);
    setUnreadCount(notificationStore.unreadCount);

    // Subscribe to store changes
    const unsubscribe = notificationStore.subscribe(() => {
      if (!mountedRef.current) return;
      setItems([...notificationStore.items]);
      setUnreadCount(notificationStore.unreadCount);
    });

    // Connect SignalR (auto-reconnect handled internally)
    notificationSignalR.start().then(() => {
      if (mountedRef.current) {
        setIsConnected(notificationSignalR.state === "Connected");
      }
    });

    // Listen for SignalR events
    const unsubNewUser = notificationSignalR.on<NewUserRegisteredPayload>(
      "new_user_registered",
      (payload) => {
        if (!mountedRef.current) return;
        notificationStore.addNewUserNotification(payload);
      }
    );

    return () => {
      mountedRef.current = false;
      unsubscribe();
      unsubNewUser();
      // Don't stop the connection here — let it persist across navigation
      // Only stop on full logout (handled in auth store)
    };
  }, []);

  const markAllRead = useCallback(() => notificationStore.markAllRead(), []);
  const markRead = useCallback((id: string) => notificationStore.markRead(id), []);
  const clearAll = useCallback(() => notificationStore.clearAll(), []);

  return {
    items,
    unreadCount,
    isConnected,
    markAllRead,
    markRead,
    clearAll,
  };
}