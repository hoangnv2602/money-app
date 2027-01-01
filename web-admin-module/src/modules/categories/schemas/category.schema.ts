import { z } from "zod";
import { CATEGORY_TYPES } from "../constants";

export const createCategorySchema = z.object({
  name: z.string().min(1, "Chưa nhập tên"),
  description: z.string().optional(),
  transactionType: z.number().refine((type) => type in CATEGORY_TYPES, "Loại không hợp lệ").optional(),
  parentId: z.string().optional(),
  isActive: z.boolean().default(true),
});

export const updateCategorySchema = z.object({
  name: z.string().min(1, "Chưa nhập tên").optional(),
  description: z.string().optional(),
  transactionType: z.number().refine((type) => type in CATEGORY_TYPES, "Loại không hợp lệ").optional(),
  parentId: z.string().optional(),
  isActive: z.boolean().optional(),
});

export type CreateCategoryFormData = z.infer<typeof createCategorySchema>;
export type UpdateCategoryFormData = z.infer<typeof updateCategorySchema>;