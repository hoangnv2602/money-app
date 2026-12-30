import { z } from "zod";

export const createCurrencySchema = z.object({
  code: z
    .string()
    .min(2, "Mã phải có ít nhất 2 ký tự")
    .max(10, "Mã tối đa 10 ký tự")
    .regex(/^[A-Za-z]+$/, "Mã chỉ gồm chữ cái, ví dụ VND"),
  name: z.string().min(1, "Tên không được để trống"),
  symbol: z.string().min(1, "Ký hiệu không được để trống").max(10, "Ký hiệu tối đa 10 ký tự"),
  sortOrder: z.coerce.number().int().optional(),
});

// Không có `code`: đổi mã sau khi tạo sẽ làm ví/ngân sách đã lưu trỏ tới một mã không
// còn khớp, xem UpdateCurrencyRequest bên api/.
export const updateCurrencySchema = z.object({
  name: z.string().min(1, "Tên không được để trống").optional(),
  symbol: z.string().min(1, "Ký hiệu không được để trống").max(10, "Ký hiệu tối đa 10 ký tự").optional(),
  isActive: z.boolean().optional(),
  sortOrder: z.coerce.number().int().optional(),
});

export type CreateCurrencyFormData = z.infer<typeof createCurrencySchema>;
export type UpdateCurrencyFormData = z.infer<typeof updateCurrencySchema>;
