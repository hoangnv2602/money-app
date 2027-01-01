import type { Transaction } from "@/modules/transactions"
import { isDebt } from "../../shared/lib/transactionType.ts"
import { similarPerson } from "../transactions/similarPerson.ts"
import type { PlannedTransaction } from "./importPlan.ts"

/** Một tên trong file gần giống người đã có (`target`); có phải cùng một người không thì người dùng quyết. */
export interface PersonMatch {
  key: string
  name: string
  target: string
}

export const personKey = (name: string) => name.trim().toLowerCase().replace(/\s+/g, " ")

/** So với sổ nợ trước, rồi tới các tên đứng trước trong chính file đó. Bản sao của `ImportPersonMatch.find` bên app. */
export function similarPeople(planned: PlannedTransaction[], history: Transaction[], ownWalletIds: Set<string>, language: string): PersonMatch[] {
  const known = new Map<string, string>()
  for (const tx of history) {
    const name = tx.counterparty?.trim() ?? ""
    const key = personKey(name)
    if (isDebt(tx.transactionType) && key && ownWalletIds.has(tx.walletId) && !known.has(key)) known.set(key, name)
  }

  const matches = new Map<string, PersonMatch>()
  for (const { row, type } of planned) {
    const name = row.person.trim()
    const key = personKey(name)
    if (!isDebt(type) || !key || known.has(key) || matches.has(key)) continue

    const target = similarPerson(name, [...known.values()], language)
    if (target) matches.set(key, { key, name, target })
    else known.set(key, name)
  }
  return [...matches.values()]
}
