import type { Category } from "./categories.api"

type Node = Pick<Category, "id" | "parentCategoryId">

/** Không để danh mục con đứng lẻ: bật con thì bật cả cha, tắt cha thì tắt cả con. Giống `CategoryVisibility` bên app. */
export function toggleHidden(hidden: string[], all: Node[], category: Node, isOn: boolean): string[] {
  const result = new Set(hidden)
  if (isOn) {
    result.delete(category.id)
    if (category.parentCategoryId) result.delete(category.parentCategoryId)
  } else {
    result.add(category.id)
    for (const child of all) if (child.parentCategoryId === category.id) result.add(child.id)
  }
  return [...result]
}
