import type { Customer } from "../types";

/**
 * Mask email for privacy
 */
export function maskEmail(email: string): string {
  const [name, domain] = email.split("@");
  if (name.length <= 2) return email;
  const masked = name[0] + "*".repeat(name.length - 2) + name[name.length - 1];
  return `${masked}@${domain}`;
}

/**
 * Format phone number for display
 */
export function formatPhoneNumber(phone?: string): string {
  if (!phone) return "-";
  return phone;
}

/**
 * Check if customer is verified
 */
export function isVerified(customer: Customer): boolean {
  return customer.emailVerified;
}