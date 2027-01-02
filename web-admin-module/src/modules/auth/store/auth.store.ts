"use client";

import type { User } from "../types/auth.types";
import { notificationSignalR } from "@/shared/notifications/notification.signalr";

// Separate storage keys
const TOKEN_KEY = "auth_token";
const USER_KEY = "auth_user";

// Get token from localStorage
export const getAuthToken = (): string | null => {
  if (typeof window === "undefined") return null;
  return localStorage.getItem(TOKEN_KEY);
};

// Set token in localStorage
export const setAuthToken = (token: string): void => {
  localStorage.setItem(TOKEN_KEY, token);
};

// Clear token from localStorage
export const clearAuthToken = (): void => {
  localStorage.removeItem(TOKEN_KEY);
  localStorage.removeItem(USER_KEY);
};

// Simple auth state manager (no zustand persist, no cookies)
// Token stored in localStorage -> accessible to middleware via cookie
export type AuthStatus = "pending" | "authed" | "anonymous";

class AuthStore {
  user: User | null = null;
  isAuthenticated = false;
  isLoading = false;

  private listeners: Set<() => void> = new Set();
  private initialized = false;

  /** Subscribe to login/logout so components can render off this store. */
  subscribe = (listener: () => void): (() => void) => {
    this.listeners.add(listener);
    return () => {
      this.listeners.delete(listener);
    };
  };

  /**
   * Snapshot for useSyncExternalStore. Reads localStorage once on first call
   * (client only) and returns a stable string afterwards.
   */
  getStatus = (): AuthStatus => {
    if (!this.initialized) {
      this.initFromStorage();
      this.initialized = true;
    }
    return this.isAuthenticated && this.user ? "authed" : "anonymous";
  };

  private notify() {
    this.listeners.forEach((listener) => listener());
  }

  login(user: User, token: string, expiresAt?: string) {
    this.user = user;
    this.isAuthenticated = true;
    localStorage.setItem(TOKEN_KEY, token);
    localStorage.setItem(USER_KEY, JSON.stringify(user));

    // Calculate max-age from expiresAt or default to 30 days
    let maxAge = 60 * 60 * 24 * 30; // 30 days default
    if (expiresAt) {
      const expMs = new Date(expiresAt).getTime();
      const nowMs = Date.now();
      const remainingSeconds = Math.floor((expMs - nowMs) / 1000);
      if (remainingSeconds > 0) {
        maxAge = remainingSeconds;
      }
    }

    // Set cookie for middleware (max 30 days even if token expires later)
    document.cookie = `auth_token=${token}; path=/; max-age=${maxAge}; SameSite=Lax`;
    this.initialized = true;
    this.notify();
  }

  updateUser(changes: Partial<User>) {
    if (!this.user) return;
    this.user = { ...this.user, ...changes };
    localStorage.setItem(USER_KEY, JSON.stringify(this.user));
    this.notify();
  }

  logout() {
    this.user = null;
    this.isAuthenticated = false;
    localStorage.removeItem(TOKEN_KEY);
    localStorage.removeItem(USER_KEY);
    document.cookie = `auth_token=; path=/; max-age=0`;
    // Tear down SignalR connection on logout
    notificationSignalR.stop();
    this.initialized = true;
    this.notify();
  }

  initFromStorage() {
    const token = localStorage.getItem(TOKEN_KEY);
    const userStr = localStorage.getItem(USER_KEY);
    if (token && userStr) {
      try {
        this.user = JSON.parse(userStr);
        this.isAuthenticated = true;
      } catch {
        localStorage.removeItem(TOKEN_KEY);
        localStorage.removeItem(USER_KEY);
      }
    }
  }
}

// Singleton store
export const authStore = new AuthStore();

// React hook to use auth store
export function useAuthStore() {
  return authStore;
}
