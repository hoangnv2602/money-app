"use client"

import { useQuery } from "@tanstack/react-query"
import type { Category, CategoryGroup } from "@/modules/categories"
import type { Transaction } from "@/modules/transactions"
import { http } from "@/shared/lib/http"
import { t } from "@/shared/lib/i18n"
import { TransactionType } from "@/shared/lib/transactionType"
import { useWrite } from "@/shared/lib/useWrite"
import { parentForImport } from "./importCategoryParent"
import type { ImportPlan, PlannedTransaction } from "./importPlan"

/** Cả sổ trong một lần, để đổi lựa chọn là thấy ngay số giao dịch. */
export const useAllTransactions = () =>
  useQuery({ queryKey: ["transactions", "export"], queryFn: () => http.get<Transaction[]>("/transactions/export") })

const MAX_NOTE = 500
const MAX_PERSON = 100

interface ImportRequest {
  id: string
  walletId: string
  categoryId?: string
  description: string
  amount: number
  transactionType: number
  transactionDate: string
  note?: string
  counterparty?: string
  dueDate?: string
}

interface ImportInput {
  plan: ImportPlan
  keepBalance: boolean
  groups: CategoryGroup[]
  /** Mã cố định cho từng dòng của file: bấm Nhập lại sau khi mạng chập chờn không ra hai khoản. */
  idOf: (key: string) => string
  /** Tên sẽ ghi vào sổ nợ, sau khi người dùng xác nhận hai tên là một người. */
  personOf: (name: string) => string
}

/** Trả về mã của mọi khoản đã ghi, để hoàn tác được. */
export const useImport = () =>
  useWrite(async ({ plan, keepBalance, groups, idOf, personOf }: ImportInput) => {
    const created = await createCategories(plan, groups, idOf)
    const requests = [
      ...(keepBalance ? balanceFixes(plan, idOf) : []),
      ...plan.transactions.map((planned) => requestOf(planned, planned.category ?? created.get(planned.newCategoryKey ?? ""), idOf, personOf)),
    ]
    await http.post<number>("/transactions/import", requests)
    return requests.map((request) => request.id)
  })

export const useUndoImport = () => useWrite((ids: string[]) => http.post<number>("/transactions/import/undo", ids))

async function createCategories(plan: ImportPlan, groups: CategoryGroup[], idOf: ImportInput["idOf"]) {
  const created = new Map<string, Category>()
  for (const group of plan.categoryGroups) {
    if (group.category) continue
    const type = group.isOutgoing ? TransactionType.Expense : TransactionType.Income
    const parent = groups.find((item) => item.categories.some((category) => category.transactionType === type))
    const family = parentForImport(group.newName, type, groups)
    const category = await http.post<Category>("/categories", {
      id: idOf(`category:${group.key}`),
      name: group.newName,
      icon: "category",
      color: "#6366F1",
      // Con phải cùng nhóm với cha, không thì server từ chối.
      categoryGroupId: family?.categoryGroupId ?? parent?.id,
      parentCategoryId: family?.id,
      transactionType: type,
    })
    created.set(group.key, category)
  }
  return created
}

function requestOf({ row, type, walletId }: PlannedTransaction, category: Category | undefined, idOf: ImportInput["idOf"], personOf: ImportInput["personOf"]): ImportRequest {
  const isDebt = type === TransactionType.Debt || type === TransactionType.DebtOut
  const { dueDate } = row
  return {
    id: idOf(`line:${row.line}`),
    walletId,
    categoryId: category?.id,
    description: category?.name ?? (row.kind === "transfer" ? t("Chuyển tiền", "Transfer") : t("Điều chỉnh số dư", "Balance adjustment")),
    amount: row.amount,
    transactionType: type,
    transactionDate: row.date.toISOString(),
    note: row.note.slice(0, MAX_NOTE) || undefined,
    counterparty: (isDebt && personOf(row.person).slice(0, MAX_PERSON)) || undefined,
    dueDate: isDebt && dueDate ? new Date(Date.UTC(dueDate.getFullYear(), dueDate.getMonth(), dueDate.getDate())).toISOString() : undefined,
  }
}

/** Đặt trước giao dịch đầu tiên của ví để số dư từng ngày sau đó khớp với lịch sử vừa nhập. */
const balanceFixes = (plan: ImportPlan, idOf: ImportInput["idOf"]): ImportRequest[] =>
  [...plan.balanceChanges]
    .filter(([, change]) => change !== 0)
    .map(([walletId, change]) => {
      const first = plan.transactions
        .filter((planned) => planned.walletId === walletId)
        .reduce((min, planned) => Math.min(min, planned.row.date.getTime()), Infinity)
      return {
        id: idOf(`fix:${walletId}`),
        walletId,
        description: t("Điều chỉnh số dư", "Balance adjustment"),
        amount: Math.abs(change),
        transactionType: change > 0 ? TransactionType.AdjustmentDecrease : TransactionType.AdjustmentIncrease,
        transactionDate: new Date(first - 60_000).toISOString(),
        note: t("Bù số dư khi nhập từ file", "Balance correction from file import"),
      }
    })
