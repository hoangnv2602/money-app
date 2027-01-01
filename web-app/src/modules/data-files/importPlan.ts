import type { Category } from "@/modules/categories"
import type { Transaction } from "@/modules/transactions"
import type { Wallet } from "@/modules/wallets"
import { isIncoming, TransactionType } from "../../shared/lib/transactionType.ts"
import { dayKey } from "../../shared/utils/month.ts"
import { fold } from "../../shared/utils/vietnamese.ts"
import { categoryGuesser } from "../transactions/guessCategory.ts"
import type { ImportIssue, ImportRow } from "./importRows.ts"
import { en, t } from "../../shared/lib/i18n.ts"
import { ENGLISH_NAMES, systemName } from "../../shared/utils/systemNames.ts"

/** Các dòng cùng một tên danh mục lạ và cùng chiều tiền, xếp chung một chỗ. */
export interface CategoryGroup {
  key: string
  /** Rỗng khi các dòng đó không ghi danh mục. */
  name: string
  newName: string
  isOutgoing: boolean
  count: number
  /** Null = tạo danh mục mới tên `newName`. */
  category: Category | null
}

export interface PlannedTransaction {
  row: ImportRow
  walletId: string
  type: number
  category: Category | null
  /** Khoá của nhóm phải tạo danh mục mới. */
  newCategoryKey: string | null
}

/** Toàn bộ những gì sẽ xảy ra khi bấm Nhập, tính trước để người dùng xem. */
export interface ImportPlan {
  transactions: PlannedTransaction[]
  issues: ImportIssue[]
  /** Số dòng đã có sẵn trong sổ nên bỏ qua. */
  duplicates: number
  /** Tên ví trong file (rỗng = file không ghi) và ví sẽ nhận. */
  wallets: Map<string, Wallet>
  categoryGroups: CategoryGroup[]
  /** Số dư từng ví hôm nay thay đổi bao nhiêu. */
  balanceChanges: Map<string, number>
}

const MAX_CATEGORY_NAME = 100

const keyOf = (text: string) => fold(text.trim())
const isOutgoing = (type: number) => !isIncoming(type)
// Đếm bằng số nguyên phần trăm đơn vị: cộng số lẻ nghìn lần là lệch.
const cents = (amount: number) => Math.round(amount * 100)

const duplicateKey = (walletId: string, date: Date, amount: number, outgoing: boolean, note?: string | null) =>
  [walletId, dayKey(date), cents(amount), outgoing, keyOf(note ?? "")].join("|")

interface PlanInput {
  rows: ImportRow[]
  issues: ImportIssue[]
  /** Ví của chính mình, không gồm ví được chia sẻ. */
  wallets: Wallet[]
  categories: Category[]
  history: Transaction[]
  now: Date
  /** Những gì người dùng tự chọn, thắng phần đoán. */
  walletChoices?: Record<string, Wallet>
  /** Null = cố ý tạo danh mục mới, kể cả khi có gợi ý sẵn. */
  categoryChoices?: Record<string, Category | null>
}

export function buildPlan({ rows, issues, wallets, categories, history, now, walletChoices = {}, categoryChoices = {} }: PlanInput): ImportPlan {
  const defaultWallet = wallets.find((wallet) => wallet.isDefault) ?? wallets[0]
  const walletOf = new Map<string, Wallet>()
  const problems = [...issues]
  const planned: PlannedTransaction[] = []
  const groups = new Map<string, CategoryGroup>()
  const byName = new Map<string, Category[]>()
  for (const category of categories) {
    // File xuất từ bản tiếng nước ngoài ghi tên danh mục có sẵn bằng thứ tiếng đó.
    const names = category.isSystem ? [category.name, ENGLISH_NAMES[category.name] ?? category.name, systemName(category.name)] : [category.name]
    for (const key of new Set(names.map(keyOf))) byName.set(key, [...(byName.get(key) ?? []), category])
  }
  const usable = { out: categories.filter((c) => isOutgoing(c.transactionType)), in: categories.filter((c) => isIncoming(c.transactionType)) }
  const guess = { out: categoryGuesser(usable.out, history), in: categoryGuesser(usable.in, history) }

  const existing = new Map<string, number>()
  for (const tx of history) {
    const key = duplicateKey(tx.walletId, new Date(tx.transactionDate), tx.amount, isOutgoing(tx.transactionType), tx.note)
    existing.set(key, (existing.get(key) ?? 0) + 1)
  }
  let duplicates = 0

  for (const row of rows) {
    const wallet =
      walletOf.get(row.wallet) ??
      walletChoices[row.wallet] ??
      wallets.find((w) => keyOf(w.name) === keyOf(row.wallet) && (!row.currency || w.currency === row.currency)) ??
      defaultWallet
    walletOf.set(row.wallet, wallet)

    if (row.currency && row.currency !== wallet.currency) {
      problems.push({ line: row.line, reason: t(`Tiền ${row.currency} không nhập được vào ví ${wallet.currency}`, en`${row.currency} amounts can't be imported into a ${wallet.currency} wallet`) })
      continue
    }

    const sameName = byName.get(keyOf(row.category)) ?? []
    const outgoing = row.isOutgoing ?? (sameName.length === 0 || isOutgoing(sameName[0].transactionType))

    // Hai ly cà phê giống hệt trong một ngày là chuyện thường, nên đếm số lần chứ không chỉ hỏi "đã có chưa".
    const key = duplicateKey(wallet.id, row.date, row.amount, outgoing, row.note)
    const seen = existing.get(key) ?? 0
    if (seen > 0) {
      existing.set(key, seen - 1)
      duplicates++
      continue
    }

    if (row.kind === "transfer" || row.kind === "adjustment") {
      // Hai vế chuyển ví phải do server ghép đôi, mà file có thể chỉ có một vế. Ghi thành điều chỉnh thì số
      // dư vẫn đúng và không bị tính là thu chi.
      const type = outgoing ? TransactionType.AdjustmentDecrease : TransactionType.AdjustmentIncrease
      planned.push({ row, walletId: wallet.id, type, category: null, newCategoryKey: null })
      continue
    }

    const side = outgoing ? "out" : "in"
    let category = sameName.find((c) => isOutgoing(c.transactionType) === outgoing) ?? null
    if (!category && !row.category && row.kind !== "debt") category = guess[side](row.note)

    let newCategoryKey: string | null = null
    if (!category) {
      const groupKey = `${outgoing ? "-" : "+"}${keyOf(row.category)}`
      let group = groups.get(groupKey)
      if (!group) {
        const name = row.category.slice(0, MAX_CATEGORY_NAME)
        group = {
          key: groupKey,
          name,
          newName: name || t("Chưa phân loại", "Uncategorized"),
          isOutgoing: outgoing,
          count: 0,
          category: groupKey in categoryChoices ? categoryChoices[groupKey] : defaultCategory(row, outgoing, usable[side]),
        }
        groups.set(groupKey, group)
      }
      group.count++
      category = group.category
      if (!category) newCategoryKey = groupKey
    }

    planned.push({
      row,
      walletId: wallet.id,
      type: category?.transactionType ?? (outgoing ? TransactionType.Expense : TransactionType.Income),
      category,
      newCategoryKey,
    })
  }

  return {
    transactions: planned,
    issues: problems.sort((a, b) => a.line - b.line),
    duplicates,
    wallets: walletOf,
    categoryGroups: [...groups.values()].sort((a, b) => b.count - a.count),
    balanceChanges: balanceChangesOf(planned, now),
  }
}

/** Khoản ghi trước cho ngày sau chưa đổi số dư, bù luôn cho nó là hôm nay lệch. */
function balanceChangesOf(planned: PlannedTransaction[], now: Date): Map<string, number> {
  const tomorrow = new Date(now.getFullYear(), now.getMonth(), now.getDate() + 1)
  const changes = new Map<string, number>()
  for (const { row, walletId, type } of planned) {
    if (row.date >= tomorrow) continue
    changes.set(walletId, (changes.get(walletId) ?? 0) + (isOutgoing(type) ? -1 : 1) * cents(row.amount))
  }
  return new Map([...changes].map(([id, amount]) => [id, amount / 100]))
}

function defaultCategory(row: ImportRow, outgoing: boolean, usable: Category[]): Category | null {
  const named = (name: string) => usable.find((c) => c.isSystem && c.name === name) ?? null
  if (row.kind === "debt") return named(outgoing ? "Cho vay" : "Đi vay")
  return !row.category && !outgoing ? named("Thu nhập khác") : null
}
