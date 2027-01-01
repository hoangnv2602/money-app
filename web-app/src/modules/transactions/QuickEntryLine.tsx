"use client"

import { useState } from "react"
import type { Category } from "@/modules/categories"
import { isMonthFirst, t } from "@/shared/lib/i18n"
import { Button } from "@/shared/ui/button"
import { Field, Input } from "@/shared/ui/field"
import { parseQuickEntry, type QuickEntry } from "./quickEntry"
import { useCategoryGuesser } from "./useCategoryGuesser"

/** Đọc một câu rồi điền các ô bên dưới, để người dùng xem lại trước khi lưu. `categories` gồm cả thu, chi và vay nợ. */
export function QuickEntryLine({
  categories,
  currency,
  onRead,
}: {
  categories: Category[]
  currency: string
  onRead: (entry: QuickEntry, category?: Category) => void
}) {
  const [text, setText] = useState("")
  const guess = useCategoryGuesser(categories, text.trim() !== "")

  const read = () => {
    if (!text.trim()) return
    const entry = parseQuickEntry(text, new Date(), currency, isMonthFirst())
    const category = entry.debtCategory ? categories.find((c) => c.isSystem && c.name === entry.debtCategory) : guess(entry.note)
    onRead(entry, category ?? undefined)
  }

  return (
    <Field label={t("Ghi nhanh", "Quick entry")}>
      {(props) => (
        <div className="flex gap-2">
          <Input
            {...props}
            autoFocus
            autoComplete="off"
            placeholder={t("Ví dụ: cà phê 35k hôm qua", "For example: coffee $4.50 yesterday")}
            value={text}
            onChange={(event) => setText(event.target.value)}
            onKeyDown={(event) => {
              // Đang gõ dấu tiếng Việt thì Enter là chốt chữ, không phải xong câu.
              if (event.key !== "Enter" || event.nativeEvent.isComposing) return
              event.preventDefault()
              read()
            }}
          />
          <Button variant="outline" disabled={!text.trim()} onClick={read}>
            {t("Điền", "Fill in")}
          </Button>
        </div>
      )}
    </Field>
  )
}
