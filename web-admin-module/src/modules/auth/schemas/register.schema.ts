import { z } from "zod";

export const registerSchema = z.object({
  email: z.string().email("Email không hợp lệ"),
  password: z.string().min(6, "Mật khẩu cần ít nhất 6 ký tự"),
  confirmPassword: z.string().min(1, "Hãy nhập lại mật khẩu"),
  fullName: z.string().min(1, "Chưa nhập họ tên"),
  phoneNumber: z.string().optional(),
}).refine((data) => data.password === data.confirmPassword, {
  message: "Hai lần nhập mật khẩu không giống nhau",
  path: ["confirmPassword"],
});

export type RegisterFormData = z.infer<typeof registerSchema>;
