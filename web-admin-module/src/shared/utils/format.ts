export function formatDate(date: string | Date): string {
  return new Date(date).toLocaleDateString("vi-VN")
}

export function formatDateTime(date: string | Date): string {
  return new Date(date).toLocaleString("vi-VN")
}

export function formatCurrency(amount: number, currency: string = "USD"): string {
  return new Intl.NumberFormat("en-US", { style: "currency", currency }).format(amount)
}

export function getInitials(name: string): string {
  return name
    .split(" ")
    .map((n) => n[0])
    .join("")
    .toUpperCase()
    .slice(0, 2)
}
