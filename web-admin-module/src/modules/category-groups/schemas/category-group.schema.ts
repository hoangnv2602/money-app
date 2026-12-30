import { z } from "zod";

export const createCategoryGroupSchema = z.object({
  name: z.string().min(1, "Name is required"),
});

export const updateCategoryGroupSchema = z.object({
  name: z.string().min(1, "Name is required").optional(),
});

export type CreateCategoryGroupFormData = z.infer<typeof createCategoryGroupSchema>;
export type UpdateCategoryGroupFormData = z.infer<typeof updateCategoryGroupSchema>;