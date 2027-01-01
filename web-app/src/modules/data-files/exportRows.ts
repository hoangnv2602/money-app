import type { Transaction } from "@/modules/transactions"
import { isDebt, isIncoming, TransactionType } from "../../shared/lib/transactionType.ts"
import type { Table } from "./cell.ts"

const HEADER = ["Ngày", "Ví", "Loại giao dịch", "Danh mục", "Số tiền", "Đơn vị tiền", "Ghi chú", "Người vay/cho vay", "Hạn trả"]

/** Trùng với nhãn trong file app xuất ra, và `KINDS` ở `importRows.ts` phải đọc lại được. */
const TYPE_NAMES: Record<number, string> = {
  [TransactionType.Income]: "Thu nhập",
  [TransactionType.Expense]: "Chi tiêu",
  [TransactionType.Debt]: "Vay/Nợ",
  [TransactionType.DebtOut]: "Vay/Nợ",
  [TransactionType.TransferOut]: "Chuyển đi",
  [TransactionType.TransferIn]: "Nhận về",
  [TransactionType.AdjustmentIncrease]: "Điều chỉnh số dư",
  [TransactionType.AdjustmentDecrease]: "Điều chỉnh số dư",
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
    tx.isTransfer ? "" : (tx.categoryName ?? ""),
    // Âm cho khoản làm giảm số dư ví, để cộng thẳng cột này trong bảng tính ra đúng chiều.
    isIncoming(tx.transactionType) ? tx.amount : -tx.amount,
    currencyOf(tx.walletId),
    tx.note ?? "",
    tx.counterparty ?? "",
    // Hạn trả là ngày lịch ghi bằng 0 giờ UTC, không đổi sang giờ của máy.
    tx.dueDate ? new Date(`${tx.dueDate.slice(0, 10)}T00:00:00`) : null,
  ]),
]
