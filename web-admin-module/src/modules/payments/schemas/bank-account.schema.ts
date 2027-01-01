import { z } from "zod"

const text = (what: string) => z.string().trim().min(1, `${what} is required`).max(100, "At most 100 characters")

export const bankAccountSchema = z.object({
  bankBin: z.string(),
  bankName: text("Bank name"),
  accountNumber: z
    .string()
    .transform((value) => value.replaceAll(" ", ""))
    .pipe(z.string().regex(/^[A-Za-z0-9]{4,30}$/, "Account number must be 4 to 30 letters or digits")),
  accountName: text("Account holder"),
  isEnabled: z.boolean(),
})

export type BankAccountFormData = z.infer<typeof bankAccountSchema>
