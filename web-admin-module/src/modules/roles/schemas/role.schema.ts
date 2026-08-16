import { z } from "zod";

export const roleTypeSchema = z.enum(["All", "Custom"]);

export const createRoleSchema = z.object({
  name: z.string().min(1, "Name is required"),
  description: z.string().optional(),
  type: roleTypeSchema.default("Custom"),
  permissionIds: z
    .array(z.string())
    .min(1, "At least one permission is required"),
});

export const updateRoleSchema = z.object({
  name: z.string().min(1, "Name is required").optional(),
  description: z.string().optional(),
  type: roleTypeSchema.optional(),
  permissionIds: z.array(z.string()).optional(),
});

export type RoleType = z.infer<typeof roleTypeSchema>;
export type CreateRoleFormData = z.infer<typeof createRoleSchema>;
export type UpdateRoleFormData = z.infer<typeof updateRoleSchema>;
