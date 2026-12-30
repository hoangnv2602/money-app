/**
 * Nối query string vào path, bỏ qua giá trị rỗng/undefined.
 *
 * Trước đây mỗi module tự dựng `URLSearchParams` bằng một chuỗi `if` gần giống nhau,
 * và mỗi bản lại quên một luật khác nhau (module `"all"`, chuỗi rỗng, số 0).
 */
export function withQuery(path: string, params?: object): string {
  if (!params) return path

  const search = new URLSearchParams()
  for (const [key, value] of Object.entries(params as Record<string, unknown>)) {
    if (value === undefined || value === null || value === "") continue
    // "all" là giá trị của mục "tất cả" ở các ô lọc — nghĩa là không lọc.
    if (value === "all") continue
    search.set(key, String(value))
  }

  const query = search.toString()
  return query ? `${path}?${query}` : path
}
