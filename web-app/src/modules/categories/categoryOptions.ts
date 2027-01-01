import type { Category } from "./categories.api"

/**
 * Danh mục cha rồi tới các con của nó, thụt vào để thấy cây. Có `usage` (số lần dùng) thì hay dùng đứng trước;
 * danh mục cha tính cả lượt dùng của các con, không thì "Ăn uống" tụt xuống chỉ vì toàn chọn "Cà phê" trong nó.
 */
export function categoryOptions(categories: Category[], usage: Record<string, number> = {}) {
  const ids = new Set(categories.map((category) => category.id))
  const used = (category: Category) => usage[category.id] ?? 0
  const childrenOf = (root: Category) => categories.filter((c) => c.parentCategoryId === root.id)
  const family = (root: Category) => childrenOf(root).reduce((sum, child) => sum + used(child), used(root))
  const sortBy = (list: Category[], count: (category: Category) => number) =>
    [...list].sort((a, b) => count(b) - count(a) || a.name.localeCompare(b.name, "vi"))

  const roots = categories.filter((c) => !c.parentCategoryId || !ids.has(c.parentCategoryId))
  return sortBy(roots, family).flatMap((root) => [
    { id: root.id, label: root.name },
    ...sortBy(childrenOf(root), used).map((child) => ({ id: child.id, label: `\u00a0\u00a0\u00a0└ ${child.name}` })),
  ])
}
