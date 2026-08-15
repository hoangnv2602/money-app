"use client";

import { useCallback, useEffect, useState, useSyncExternalStore } from "react";
import { notificationSignalR } from "./notification.signalr.service";
import { notificationStore } from "./notification.store";
import type { NotificationItem, NewUserRegisteredPayload } from "./notification.types";

/** Stable empty snapshot for server rendering — a new [] each call would loop React. */
const EMPTY_ITEMS: NotificationItem[] = [];

/**
 * React hook for real-time notifications.
 * Manages SignalR lifecycle and notification state.
 *
 * Call `useNotifications()` once at the layout level (above all pages).
 */
export function useNotifications() {
  const items = useSyncExternalStore(
    notificationStore.subscribe,
    notificationStore.getItems,
    () => EMPTY_ITEMS
  );
  const unreadCount = useSyncExternalStore(
    notificationStore.subscribe,
    notificationStore.getUnreadCount,
    () => 0
  );
  const [isConnected, setIsConnected] = useState(false);

  useEffect(() => {
    let active = true;

    // Connect SignalR (auto-reconnect handled internally)
    notificationSignalR.start().then(() => {
      if (active) {
        setIsConnected(notificationSignalR.state === "Connected");
      }
    });

    const unsubNewUser = notificationSignalR.on<NewUserRegisteredPayload>(
      "new_user_registered",
      (payload) => notificationStore.addNewUserNotification(payload)
    );

    return () => {
      active = false;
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
