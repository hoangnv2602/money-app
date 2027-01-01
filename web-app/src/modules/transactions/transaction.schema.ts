import { z } from "zod"
import { t } from "@/shared/lib/i18n"

/** Cùng luật với nút Lưu của app; giới hạn độ dài thì để API trả lời. */
export const transactionSchema = z
  .object({
    tab: z.enum(["expense", "income", "debt"]),
    amount: z.string().refine((value) => Number(value) > 0, t("Nhập số tiền lớn hơn 0.", "Enter an amount greater than 0.")),
    categoryId: z.string().min(1, t("Chọn danh mục.", "Choose a category.")),
    walletId: z.string().min(1, t("Chọn ví.", "Choose a wallet.")),
    date: z.string().min(1, t("Chọn ngày.", "Choose a date.")),
    note: z.string(),
    counterparty: z.string(),
    dueDate: z.string(),
    excludeFromReport: z.boolean(),
    eventId: z.string(),
  })
  // Sổ nợ gom theo tên người: không có tên thì khoản này không hiện ở đó.
  .refine((form) => form.tab !== "debt" || form.counterparty.trim() !== "", {
    path: ["counterparty"],
    message: t("Nhập tên người vay hoặc cho vay.", "Enter the name of the borrower or lender."),
  })

export type TransactionForm = z.infer<typeof transactionSchema>
export type Tab = TransactionForm["tab"]
