import type { Category } from "./categories.api"

/** Danh mục cha rồi tới các con của nó, thụt vào để thấy cây. */
export function categoryOptions(categories: Category[]) {
  const ids = new Set(categories.map((category) => category.id))
  const compare = (a: Category, b: Category) => a.name.localeCompare(b.name, "vi")
  const roots = categories.filter((c) => !c.parentCategoryId || !ids.has(c.parentCategoryId)).sort(compare)
  return roots.flatMap((root) => [
    { id: root.id, label: root.name },
    ...categories
      .filter((child) => child.parentCategoryId === root.id)
      .sort(compare)
      .map((child) => ({ id: child.id, label: `\u00a0\u00a0\u00a0└ ${child.name}` })),
  ])
}
