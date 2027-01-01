import { z } from "zod"

const text = (what: string) => z.string().trim().min(1, `Chưa nhập ${what}`).max(100, "Nhiều nhất 100 ký tự")

export const bankAccountSchema = z.object({
  bankBin: z.string(),
  bankName: text("tên ngân hàng"),
  accountNumber: z
    .string()
    .transform((value) => value.replaceAll(" ", ""))
    .pipe(z.string().regex(/^[A-Za-z0-9]{4,30}$/, "Số tài khoản gồm 4 đến 30 chữ cái hoặc chữ số")),
  accountName: text("tên chủ tài khoản"),
  isEnabled: z.boolean(),
})

export type BankAccountFormData = z.infer<typeof bankAccountSchema>
