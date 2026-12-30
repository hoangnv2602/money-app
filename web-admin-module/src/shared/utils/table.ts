import type { SortDirection } from "@/shared/components/DataTable"

interface LocalTableOptions<T> {
  search: string
  searchText: (item: T) => string
  isActive?: string
  sortKey: string
  sortDirection: SortDirection
  page: number
  pageSize: number
}

/**
 * Tìm, lọc, sắp xếp và phân trang ngay trên trình duyệt, dành cho API trả trọn danh sách
 * trong một lần (danh mục, gói). API có phân trang thì phải để server làm: lọc ở đây chỉ
 * thấy được một trang.
 */
export function applyLocalTable<T extends { isActive?: boolean }>(
  items: T[],
  { search, searchText, isActive = "all", sortKey, sortDirection, page, pageSize }: LocalTableOptions<T>,
): { rows: T[]; total: number } {
  const term = search.trim().toLowerCase()
  const matched = items.filter(
    (item) =>
      (!term || searchText(item).toLowerCase().includes(term)) &&
      (isActive === "all" || String(item.isActive ?? false) === isActive),
  )

  if (sortKey && sortDirection) {
    const sign = sortDirection === "asc" ? 1 : -1
    matched.sort((a, b) => sign * compare(valueOf(a, sortKey), valueOf(b, sortKey)))
  }

  return { rows: matched.slice((page - 1) * pageSize, page * pageSize), total: matched.length }
}

function valueOf(item: object, key: string): unknown {
  const value = (item as Record<string, unknown>)[key]
  return Array.isArray(value) ? value.length : value
}

function compare(a: unknown, b: unknown): number {
  if (typeof a === "number" && typeof b === "number") return a - b
  return String(a ?? "").localeCompare(String(b ?? ""), "vi")
}
