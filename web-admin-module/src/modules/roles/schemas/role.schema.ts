import { z } from "zod";

export const roleTypeSchema = z.enum(["All", "Custom"]);

/**
 * Form vai trò luôn thu đủ mọi trường, nên tạo và sửa dùng chung một schema.
 * Trước đây có thêm `updateRoleSchema` với mọi trường optional, và `RoleForm` phải nhận
 * union của hai kiểu — union đó là nguồn của lỗi type ở cả CreateRolePage và EditRolePage.
 */
export const roleFormSchema = z.object({
  name: z.string().min(1, "Name is required"),
  description: z.string().optional(),
  type: roleTypeSchema,
  permissionIds: z.array(z.string()),
});

export type RoleFormData = z.infer<typeof roleFormSchema>;
