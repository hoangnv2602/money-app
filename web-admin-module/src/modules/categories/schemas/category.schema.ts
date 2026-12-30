import { z } from "zod";
import { CATEGORY_TYPES } from "../constants";

export const createCategorySchema = z.object({
  name: z.string().min(1, "Name is required"),
  description: z.string().optional(),
  transactionType: z.number().refine((type) => type in CATEGORY_TYPES, "Invalid type").optional(),
  parentId: z.string().optional(),
  isActive: z.boolean().default(true),
});

export const updateCategorySchema = z.object({
  name: z.string().min(1, "Name is required").optional(),
  description: z.string().optional(),
  transactionType: z.number().refine((type) => type in CATEGORY_TYPES, "Invalid type").optional(),
  parentId: z.string().optional(),
  isActive: z.boolean().optional(),
});

export type CreateCategoryFormData = z.infer<typeof createCategorySchema>;
export type UpdateCategoryFormData = z.infer<typeof updateCategorySchema>;