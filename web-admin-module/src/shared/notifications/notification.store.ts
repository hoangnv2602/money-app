import type { NotificationItem, NewUserRegisteredPayload, ReportedTransfer } from "./notification.types";

const STORAGE_KEY = "admin_notifications";
const MAX_STORED = 50;
const LAST_TRANSFER_KEY = "admin_last_transfer";

/**
 * Snapshots are immutable: every mutation replaces `_items` instead of editing it
 * in place, so `useSyncExternalStore` can tell that something changed.
 */
class NotificationStore {
  private _items: NotificationItem[] = [];
  private _unreadCount = 0;
  private listeners: Set<() => void> = new Set();

  constructor() {
    this.loadFromStorage();
  }

  private loadFromStorage() {
    if (typeof window === "undefined") return;
    try {
      const raw = localStorage.getItem(STORAGE_KEY);
      if (raw) {
        const parsed = JSON.parse(raw) as NotificationItem[];
        this._items = parsed.map((n) => ({ ...n, createdAt: new Date(n.createdAt) }));
        this._unreadCount = this._items.filter((n) => !n.read).length;
      }
    } catch {
      localStorage.removeItem(STORAGE_KEY);
    }
  }

  private persist() {
    if (typeof window === "undefined") return;
    try {
      // Only store last MAX_STORED items (already newest-first)
      const toSave = this._items.slice(0, MAX_STORED);
      localStorage.setItem(STORAGE_KEY, JSON.stringify(toSave));
    } catch {
      // Storage quota exceeded — ignore
    }
  }

  private notify() {
    this.listeners.forEach((cb) => cb());
  }

  get items(): NotificationItem[] {
    return this._items;
  }

  get unreadCount(): number {
    return this._unreadCount;
  }

  subscribe = (listener: () => void): (() => void) => {
    this.listeners.add(listener);
    return () => {
      this.listeners.delete(listener);
    };
  };

  getItems = (): NotificationItem[] => this._items;

  getUnreadCount = (): number => this._unreadCount;

  addNewUserNotification(payload: NewUserRegisteredPayload) {
    const item: NotificationItem = {
      id: `notif-${Date.now()}-${Math.random().toString(36).slice(2)}`,
      type: "new_user_registered",
      title: "Khách hàng mới",
      message: `${payload.fullName} (${payload.email}) vừa đăng ký`,
      userId: payload.userId,
      href: "/customers",
      read: false,
      createdAt: new Date(payload.createdAt),
      payload,
    };

    this._items = [item, ...this._items];
    this._unreadCount++;
    this.persist();
    this.notify();
  }

  /** Danh sách được hỏi lại định kỳ nên phải nhớ mốc đã báo, không thì mỗi phút báo lại một lần. */
  addTransfers(orders: ReportedTransfer[]) {
    const last = localStorage.getItem(LAST_TRANSFER_KEY) ?? "";
    const fresh = orders
      .filter((o): o is ReportedTransfer & { reportedAt: string } => !!o.reportedAt && Date.parse(o.reportedAt) > (Date.parse(last) || 0))
      .sort((a, b) => Date.parse(b.reportedAt) - Date.parse(a.reportedAt));
    if (fresh.length === 0) return;

    localStorage.setItem(LAST_TRANSFER_KEY, fresh[0].reportedAt);
    this._items = [
      ...fresh.map((order): NotificationItem => ({
        id: `transfer-${order.code}`,
        type: "transfer_reported",
        title: "Đơn chuyển khoản chờ xác nhận",
        message: `${order.customerName ?? "Một khách hàng"} báo đã chuyển ${order.amount.toLocaleString("vi-VN")} đ, mã ${order.code}`,
        href: "/payments",
        read: false,
        createdAt: new Date(order.reportedAt),
      })),
      ...this._items,
    ];
    this._unreadCount += fresh.length;
    this.persist();
    this.notify();
  }

  markAllRead() {
    this._items = this._items.map((n) => (n.read ? n : { ...n, read: true }));
    this._unreadCount = 0;
    this.persist();
    this.notify();
  }

  markRead(id: string) {
    const item = this._items.find((n) => n.id === id);
    if (item && !item.read) {
      this._items = this._items.map((n) => (n.id === id ? { ...n, read: true } : n));
      this._unreadCount = Math.max(0, this._unreadCount - 1);
      this.persist();
      this.notify();
    }
  }

  clearAll() {
    this._items = [];
    this._unreadCount = 0;
    localStorage.removeItem(STORAGE_KEY);
    this.notify();
  }
}

export const notificationStore = new NotificationStore();