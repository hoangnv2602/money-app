import { z } from "zod";

export const createProductSchema = z.object({
  name: z.string().min(1, "Product name is required"),
  description: z.string().optional(),
  price: z.number().min(0, "Price must be 0 or greater"),
  categoryId: z.string().optional(),
  imageUrl: z.string().url("Invalid URL").optional().or(z.literal("")),
  isActive: z.boolean().default(true),
});

export const updateProductSchema = z.object({
  name: z.string().min(1, "Product name is required").optional(),
  description: z.string().optional(),
  price: z.number().min(0, "Price must be 0 or greater").optional(),
  categoryId: z.string().optional(),
  imageUrl: z.string().url("Invalid URL").optional().or(z.literal("")),
  isActive: z.boolean().optional(),
});

export type CreateProductFormData = z.infer<typeof createProductSchema>;
export type UpdateProductFormData = z.infer<typeof updateProductSchema>;