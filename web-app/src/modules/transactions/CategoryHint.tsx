"use client"

import type { Category } from "@/modules/categories"
import { useCategoryGuesser } from "./useCategoryGuesser"

/** Chỉ gợi ý, người dùng bấm mới nhận. */
export function CategoryHint({ note, categories, onPick }: { note: string; categories: Category[]; onPick: (category: Category) => void }) {
  const category = useCategoryGuesser(categories, note.trim() !== "")(note)

  return (
    category && (
      <p className="-mt-2 text-sm text-muted">
        Có phải danh mục{" "}
        <button type="button" className="font-medium text-primary hover:underline" onClick={() => onPick(category)}>
          {category.name}
        </button>
        ?
      </p>
    )
  )
}
