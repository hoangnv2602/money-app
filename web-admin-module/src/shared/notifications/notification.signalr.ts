import * as signalR from "@microsoft/signalr";
import { API_BASE_URL } from "@/configs/constants";
import { getAuthToken } from "@/modules/auth/store";
import type { NewUserRegisteredPayload } from "./notification.types";

const HUB_URL = `${API_BASE_URL}/hubs/notification`;

/**
 * Singleton SignalR connection for real-time notifications.
 * Auto-reconnects on disconnect.
 */
class NotificationSignalRService {
  private connection: signalR.HubConnection | null = null;
  private listeners: Map<string, Set<(payload: unknown) => void>> = new Map();
  private reconnectAttempts = 0;
  private maxReconnectAttempts = 10;
  private reconnectIntervalMs = 3000;

  /**
   * Start the SignalR connection. Idempotent — safe to call multiple times.
   * JWT token is passed via query string since SignalR can't use Bearer header.
   */
  async start(): Promise<void> {
    if (this.connection?.state === signalR.HubConnectionState.Connected) {
      return;
    }

    const token = getAuthToken();
    if (!token) {
      console.warn("[NotificationHub] No auth token — skipping connection");
      return;
    }

    // Tear down existing connection if any
    await this.stop();

    this.connection = new signalR.HubConnectionBuilder()
      .withUrl(HUB_URL, {
        accessTokenFactory: () => token,
        withCredentials: true,
      })
      .withAutomaticReconnect({
        nextRetryDelayInMilliseconds: () => {
          this.reconnectAttempts++;
          if (this.reconnectAttempts > this.maxReconnectAttempts) {
            console.error("[NotificationHub] Max reconnect attempts reached");
            return null; // Stop reconnecting
          }
          console.warn(
            `[NotificationHub] Reconnecting in ${this.reconnectIntervalMs}ms (attempt ${this.reconnectAttempts})`
          );
          return this.reconnectIntervalMs;
        },
      })
      .configureLogging(signalR.LogLevel.Warning)
      .build();

    // ── Event handlers ──────────────────────────────────────────────
    this.connection.on(
      "OnNewUserRegistered",
      (payload: NewUserRegisteredPayload) => {
        console.info("[NotificationHub] OnNewUserRegistered", payload);
        this.emit("new_user_registered", payload);
      }
    );

    this.connection.on("OnTransferReported", () => this.emit("transfer_reported", null));

    this.connection.on("ReceiveBroadcast", (message: string) => {
      console.info("[NotificationHub] ReceiveBroadcast", message);
      this.emit("broadcast", message);
    });

    this.connection.onclose = (error) => {
      if (error) {
        console.error("[NotificationHub] Connection closed with error", error);
      } else {
        console.warn("[NotificationHub] Connection closed gracefully");
      }
    };

    this.connection.onreconnecting((error?: Error | undefined) => {
      console.warn("[NotificationHub] Reconnecting...", error?.message);
    });

    this.connection.onreconnected((connectionId?: string) => {
      console.info(`[NotificationHub] Reconnected as ${connectionId}`);
      this.reconnectAttempts = 0;
    });

    // ── Start connection ─────────────────────────────────────────────
    try {
      await this.connection.start();
      console.info(`[NotificationHub] Connected (${this.connection.connectionId})`);
      this.reconnectAttempts = 0;
    } catch (error) {
      console.error("[NotificationHub] Failed to connect", error);
    }
  }

  /**
   * Stop and dispose the SignalR connection.
   */
  async stop(): Promise<void> {
    if (this.connection) {
      this.connection.off("OnNewUserRegistered");
      this.connection.off("OnTransferReported");
      this.connection.off("ReceiveBroadcast");
      try {
        await this.connection.stop();
      } catch {
        // ignore
      }
      this.connection = null;
    }
  }

  /**
   * Register a listener for a specific event.
   * Returns an unsubscribe function.
   */
  on<T = unknown>(event: string, handler: (payload: T) => void): () => void {
    if (!this.listeners.has(event)) {
      this.listeners.set(event, new Set());
    }
    // The caller declares the payload type at this boundary; keep the erased
    // reference so unsubscribing removes the same function object.
    const erasedHandler = handler as (payload: unknown) => void;
    this.listeners.get(event)!.add(erasedHandler);
    return () => this.listeners.get(event)?.delete(erasedHandler);
  }

  /**
   * Emit an event to all registered listeners (internal use).
   */
  private emit(event: string, payload: unknown): void {
    this.listeners.get(event)?.forEach((handler) => {
      try {
        handler(payload);
      } catch (error) {
        console.error(`[NotificationHub] Handler error for event ${event}`, error);
      }
    });
  }

  get state(): signalR.HubConnectionState {
    return this.connection?.state ?? signalR.HubConnectionState.Disconnected;
  }
}

// Singleton export
export const notificationSignalR = new NotificationSignalRService();