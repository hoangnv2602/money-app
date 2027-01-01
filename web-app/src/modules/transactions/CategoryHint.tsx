"use client"

import type { Category } from "@/modules/categories"
import { t } from "@/shared/lib/i18n"
import { systemName } from "@/shared/utils/systemNames"
import { useCategoryGuesser } from "./useCategoryGuesser"

/** Chỉ gợi ý, người dùng bấm mới nhận. */
export function CategoryHint({ note, categories, onPick }: { note: string; categories: Category[]; onPick: (category: Category) => void }) {
  const category = useCategoryGuesser(categories, note.trim() !== "")(note)

  return (
    category && (
      <p className="-mt-2 text-sm text-muted">
        {t("Có phải danh mục", "Is the category")}{" "}
        <button type="button" className="font-medium text-primary hover:underline" onClick={() => onPick(category)}>
          {systemName(category.name)}
        </button>
        ?
      </p>
    )
  )
}
