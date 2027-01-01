export function statusColor(isActive: boolean): string {
  return isActive ? "bg-success/10 text-success" : "bg-destructive/10 text-destructive";
}

export function statusLabel(isActive: boolean): string {
  return isActive ? "Đang hoạt động" : "Đã tắt";
}
