import { z } from "zod";

export const createCategoryGroupSchema = z.object({
  name: z.string().min(1, "Name is required"),
  description: z.string().optional(),
  isActive: z.boolean().default(true),
});

export const updateCategoryGroupSchema = z.object({
  name: z.string().min(1, "Name is required").optional(),
  description: z.string().optional(),
  isActive: z.boolean().optional(),
});

export type CreateCategoryGroupFormData = z.infer<typeof createCategoryGroupSchema>;
export type UpdateCategoryGroupFormData = z.infer<typeof updateCategoryGroupSchema>;