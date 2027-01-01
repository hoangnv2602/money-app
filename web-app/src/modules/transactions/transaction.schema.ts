import { z } from "zod"

/** Cùng luật với nút Lưu của app; giới hạn độ dài thì để API trả lời. */
export const transactionSchema = z
  .object({
    tab: z.enum(["expense", "income", "debt"]),
    amount: z.string().refine((value) => Number(value) > 0, "Nhập số tiền lớn hơn 0."),
    categoryId: z.string().min(1, "Chọn danh mục."),
    walletId: z.string().min(1, "Chọn ví."),
    date: z.string().min(1, "Chọn ngày."),
    note: z.string(),
    counterparty: z.string(),
    dueDate: z.string(),
    excludeFromReport: z.boolean(),
    eventId: z.string(),
  })
  // Sổ nợ gom theo tên người: không có tên thì khoản này không hiện ở đó.
  .refine((form) => form.tab !== "debt" || form.counterparty.trim() !== "", {
    path: ["counterparty"],
    message: "Nhập tên người vay hoặc cho vay.",
  })

export type TransactionForm = z.infer<typeof transactionSchema>
export type Tab = TransactionForm["tab"]
