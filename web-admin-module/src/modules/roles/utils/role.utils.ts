export function statusColor(isActive: boolean): string {
  return isActive ? "bg-green-100 text-green-800" : "bg-red-100 text-red-800";
}

export function statusLabel(isActive: boolean): string {
  return isActive ? "Active" : "Inactive";
}
