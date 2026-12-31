/** Trùng số với `TransactionType` bên api/. */
export const TransactionType = {
  Income: 1, Expense: 2, Debt: 3, TransferOut: 4, TransferIn: 5, DebtOut: 6, AdjustmentIncrease: 7, AdjustmentDecrease: 8,
} as const

export const isDebt = (type: number) => type === TransactionType.Debt || type === TransactionType.DebtOut

export const isIncoming = (type: number) =>
  type === TransactionType.Income || type === TransactionType.Debt ||
  type === TransactionType.TransferIn || type === TransactionType.AdjustmentIncrease
