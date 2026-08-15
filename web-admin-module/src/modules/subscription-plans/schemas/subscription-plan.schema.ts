import { z } from "zod";

export const createSubscriptionPlanSchema = z.object({
  name: z.string().min(1, "Name is required"),
  description: z.string().optional(),
  price: z.number().min(0, "Price must be positive"),
  durationDays: z.number().int().min(1, "Duration must be at least 1 day"),
  features: z.array(z.string()).optional().default([]),
  isActive: z.boolean().optional().default(true),
  isDefault: z.boolean().optional().default(false),
});

export const updateSubscriptionPlanSchema = z.object({
  name: z.string().min(1).optional(),
  description: z.string().optional(),
  price: z.number().min(0).optional(),
  durationDays: z.number().int().min(1).optional(),
  features: z.array(z.string()).optional(),
  isActive: z.boolean().optional(),
  isDefault: z.boolean().optional(),
});

export type CreateSubscriptionPlanFormData = z.infer<typeof createSubscriptionPlanSchema>;
export type UpdateSubscriptionPlanFormData = z.infer<typeof updateSubscriptionPlanSchema>;