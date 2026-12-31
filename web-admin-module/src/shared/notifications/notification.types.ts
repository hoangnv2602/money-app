/**
 * Payload received when a new user registers from mobile/app client
 */
export interface NewUserRegisteredPayload {
  userId: string; // Guid
  fullName: string;
  email: string;
  createdAt: string; // ISO 8601
}

/** Đơn khách vừa báo đã chuyển khoản. */
export interface ReportedTransfer {
  code: string;
  amount: number;
  customerName?: string | null;
  reportedAt?: string | null;
}

/**
 * A single notification item for the UI list
 */
export interface NotificationItem {
  id: string;
  type: "new_user_registered" | "transfer_reported" | "system";
  title: string;
  message: string;
  userId?: string; // Guid
  /** Trang mở ra khi bấm vào thông báo. */
  href?: string;
  read: boolean;
  createdAt: Date;
  payload?: NewUserRegisteredPayload;
}