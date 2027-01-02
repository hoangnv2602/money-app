"use client"

import { useDebtBook } from "@/modules/debts/debts.api"
import { en, language, t } from "@/shared/lib/i18n"
import { similarPerson } from "./similarPerson"

/** Chỉ gợi ý: hai tên gần giống vẫn có thể là hai người. */
export function PersonHint({ person, onPick }: { person: string; onPick: (name: string) => void }) {
  const { data } = useDebtBook()
  const name = similarPerson(person, data?.debts.map((debt) => debt.name) ?? [], language)

  return (
    name && (
      <button type="button" className="mt-1.5 text-start rounded-lg bg-primary/10 px-3 py-1.5 text-sm font-medium text-primary hover:bg-primary/20" onClick={() => onPick(name)}>
        {t(`Dùng tên đã có trong sổ nợ: ${name}`, en`Use the name already in your debt book: ${name}`)}
      </button>
    )
  )
}
