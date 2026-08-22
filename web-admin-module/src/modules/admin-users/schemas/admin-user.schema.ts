import { z } from "zod";

/**
 * Form tài khoản quản trị. Tạo và sửa dùng chung một hình dạng dữ liệu, chỉ khác luật
 * kiểm mật khẩu — nhờ vậy `AdminUserFormData` là một kiểu duy nhất.
 *
 * Trước đây có hai schema với hai hình dạng khác nhau (`password` chỉ có ở bản tạo),
 * nên dialog phải nhận union của hai kiểu và `errors.password` không tồn tại trên union.
 */
const adminUserFormFields = z.object({
  email: z.string().email("Invalid email address"),

  /** Chuỗi rỗng nghĩa là giữ mật khẩu cũ — chỉ hợp lệ khi đang sửa. */
  password: z.string(),

  fullName: z.string().min(1, "Full name is required"),
  phoneNumber: z.string().optional(),
  roleId: z.string().optional(),
  isActive: z.boolean().optional(),
});

const MIN_PASSWORD = 6;
const passwordTooShort = {
  path: ["password"],
  message: `Password must be at least ${MIN_PASSWORD} characters`,
};

export const createAdminUserSchema = adminUserFormFields
  .refine((data) => data.password.length >= MIN_PASSWORD, passwordTooShort)
  // CreateAdminUserRequest.RoleId bên api/ là Guid không nullable, nên bỏ trống là
  // nhận 400 chứ không phải tạo được tài khoản không có vai trò.
  .refine((data) => !!data.roleId, {
    path: ["roleId"],
    message: "Role is required",
  });

export const updateAdminUserSchema = adminUserFormFields.refine(
  (data) => data.password === "" || data.password.length >= MIN_PASSWORD,
  passwordTooShort
);

export type AdminUserFormData = z.infer<typeof adminUserFormFields>;
