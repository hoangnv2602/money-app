export function formatPrice(price: number): string {
  return new Intl.NumberFormat("vi-VN", {
    style: "currency",
    currency: "VND",
  }).format(price);
}

export function formatDuration(days: number): string {
  if (days === 7) return "Weekly";
  if (days === 30) return "Monthly";
  if (days === 365) return "Yearly";
  return `${days} days`;
}
