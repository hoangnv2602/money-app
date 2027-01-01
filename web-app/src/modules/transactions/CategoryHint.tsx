"use client"

import { useQuery } from "@tanstack/react-query"
import { useMemo } from "react"
import type { Category } from "@/modules/categories"
import { http } from "@/shared/lib/http"
import { withQuery } from "@/shared/lib/query"
import { categoryGuesser } from "./guessCategory"
import type { Transaction } from "./transactions.api"

/** Đoán danh mục từ ghi chú. Chỉ gợi ý, người dùng bấm mới nhận. */
export function CategoryHint({ note, categories, onPick }: { note: string; categories: Category[]; onPick: (category: Category) => void }) {
  const { data } = useQuery({
    queryKey: ["transactions", "recent"],
    queryFn: () => http.getPaged<Transaction>(withQuery("/transactions", { page: 1, pageSize: 100 })),
    enabled: note.trim() !== "",
  })
  const guess = useMemo(() => categoryGuesser(categories, data?.items ?? []), [categories, data])
  const category = guess(note)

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
