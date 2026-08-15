/**
 * Payload received when a new user registers from mobile/app client
 */
export interface NewUserRegisteredPayload {
  userId: string; // Guid
  fullName: string;
  email: string;
  createdAt: string; // ISO 8601
}

/**
 * A single notification item for the UI list
 */
export interface NotificationItem {
  id: string;
  type: "new_user_registered" | "system";
  title: string;
  message: string;
  userId?: string; // Guid
  read: boolean;
  createdAt: Date;
  payload?: NewUserRegisteredPayload;
}