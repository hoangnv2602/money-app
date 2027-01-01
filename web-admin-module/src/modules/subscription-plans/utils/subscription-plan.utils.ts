export function formatPrice(price: number): string {
  return new Intl.NumberFormat("vi-VN", {
    style: "currency",
    currency: "VND",
  }).format(price);
}

export function formatDuration(days: number): string {
  if (days === 7) return "Hằng tuần";
  if (days === 30) return "Hằng tháng";
  if (days === 365) return "Hằng năm";
  return `${days} ngày`;
}
