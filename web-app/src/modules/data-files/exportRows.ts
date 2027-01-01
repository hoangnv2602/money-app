import type { Transaction } from "@/modules/transactions"
import { isDebt, isIncoming, TransactionType } from "../../shared/lib/transactionType.ts"
import type { Table } from "./cell.ts"
import { t } from "../../shared/lib/i18n.ts"
import { systemName } from "../../shared/utils/systemNames.ts"

export const HEADER = [t("Ngày", "Date"), t("Ví", "Wallet"), t("Loại giao dịch", "Transaction type"), t("Danh mục", "Category"), t("Số tiền", "Amount"), t("Đơn vị tiền", "Currency"), t("Ghi chú", "Note"), t("Người vay/cho vay", "Borrower/Lender"), t("Hạn trả", "Due date")]

/** Trùng với nhãn trong file app xuất ra. `importRows.ts` đọc lại được vì so thẳng với bảng này. */
export const TYPE_NAMES: Record<number, string> = {
  [TransactionType.Income]: t("Thu nhập", "Income"),
  [TransactionType.Expense]: t("Chi tiêu", "Expense"),
  [TransactionType.Debt]: t("Vay/Nợ", "Debt"),
  [TransactionType.DebtOut]: t("Vay/Nợ", "Debt"),
  [TransactionType.TransferOut]: t("Chuyển đi", "Transfer out"),
  [TransactionType.TransferIn]: t("Nhận về", "Transfer in"),
  [TransactionType.AdjustmentIncrease]: t("Điều chỉnh số dư", "Balance adjustment"),
  [TransactionType.AdjustmentDecrease]: t("Điều chỉnh số dư", "Balance adjustment"),
}

export type ExportType = "all" | "expense" | "income" | "debt"

export const matchesType = (tx: Transaction, type: ExportType) =>
  type === "all" ||
  (type === "debt" ? isDebt(tx.transactionType) : tx.transactionType === (type === "income" ? TransactionType.Income : TransactionType.Expense))

/** Bảng gồm cả dòng tiêu đề, giữ nguyên thứ tự được đưa vào. Chung cho cả CSV lẫn Excel. */
export const exportRows = (transactions: Transaction[], currencyOf: (walletId: string) => string): Table => [
  HEADER,
  ...transactions.map((tx) => [
    new Date(tx.transactionDate),
    tx.walletName ?? "",
    TYPE_NAMES[tx.transactionType] ?? "",
    tx.isTransfer ? "" : systemName(tx.categoryName ?? ""),
    // Âm cho khoản làm giảm số dư ví, để cộng thẳng cột này trong bảng tính ra đúng chiều.
    isIncoming(tx.transactionType) ? tx.amount : -tx.amount,
    currencyOf(tx.walletId),
    tx.note ?? "",
    tx.counterparty ?? "",
    // Hạn trả là ngày lịch ghi bằng 0 giờ UTC, không đổi sang giờ của máy.
    tx.dueDate ? new Date(`${tx.dueDate.slice(0, 10)}T00:00:00`) : null,
  ]),
]
