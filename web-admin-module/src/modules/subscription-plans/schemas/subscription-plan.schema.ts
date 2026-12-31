import { z } from "zod"

export const subscriptionPlanSchema = z
  .object({
    name: z.string().trim().min(1, "Name is required"),
    description: z.string(),
    price: z.number("Price is required").min(0, "Price must be positive"),
    /** Ô để trống là không khuyến mãi. */
    discountedPrice: z.number().positive("Sale price must be greater than 0").nullable(),
    durationDays: z.number("Duration is required").int().min(1, "Duration must be at least 1 day"),
    maxDevices: z.number("Device limit is required").int().min(1, "At least 1 device").max(50, "At most 50 devices"),
    isActive: z.boolean(),
  })
  .refine((plan) => plan.discountedPrice === null || plan.discountedPrice < plan.price, {
    path: ["discountedPrice"],
    message: "Sale price must be lower than the price",
  })

export type SubscriptionPlanFormData = z.infer<typeof subscriptionPlanSchema>
