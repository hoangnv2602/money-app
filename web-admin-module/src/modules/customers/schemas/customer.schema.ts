import { z } from "zod";

export const createCustomerSchema = z.object({
  fullName: z.string().min(1, "Chưa nhập họ tên"),
  email: z.string().email("Email không hợp lệ"),
  password: z.string().min(6, "Mật khẩu phải có ít nhất 6 ký tự"),
  phoneNumber: z.string().optional(),
});

export const updateCustomerSchema = z.object({
  fullName: z.string().min(1, "Chưa nhập họ tên").optional(),
  email: z.string().email("Email không hợp lệ").optional(),
  phoneNumber: z.string().optional(),
  isActive: z.boolean().optional(),
});

export type CreateCustomerFormData = z.infer<typeof createCustomerSchema>;
export type UpdateCustomerFormData = z.infer<typeof updateCustomerSchema>;