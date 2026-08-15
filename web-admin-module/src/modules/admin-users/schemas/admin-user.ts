import { z } from "zod"

export const createAdminUserSchema = z.object({
  email: z.string().email("Invalid email address"),
  password: z.string().min(6, "Password must be at least 6 characters"),
  fullName: z.string().min(1, "Full name is required"),
  phoneNumber: z.string().optional(),
  roleId: z.string().uuid("Please select a role"),
  isActive: z.boolean(),
})

export const updateAdminUserSchema = z.object({
  email: z.string().email("Invalid email address").optional(),
  password: z.string().min(6, "Password must be at least 6 characters").optional().or(z.literal("")),
  fullName: z.string().min(1, "Full name is required").optional(),
  phoneNumber: z.string().optional(),
  roleId: z.string().uuid("Please select a role").optional(),
  isActive: z.boolean().optional(),
})

export type CreateAdminUserFormData = z.infer<typeof createAdminUserSchema>
export type UpdateAdminUserFormData = z.infer<typeof updateAdminUserSchema>