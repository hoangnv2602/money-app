import { z } from "zod"

export const subscriptionPlanSchema = z
  .object({
    name: z.string().trim().min(1, "Chưa nhập tên"),
    description: z.string(),
    price: z.number("Chưa nhập giá").min(0, "Giá không được âm"),
    /** Ô để trống là không khuyến mãi. */
    discountedPrice: z.number().positive("Giá khuyến mãi phải lớn hơn 0").nullable(),
    durationDays: z.number("Chưa nhập thời hạn").int().min(1, "Thời hạn ít nhất 1 ngày"),
    maxDevices: z.number("Chưa nhập số thiết bị").int().min(1, "Ít nhất 1 thiết bị").max(50, "Nhiều nhất 50 thiết bị"),
    isActive: z.boolean(),
  })
  .refine((plan) => plan.discountedPrice === null || plan.discountedPrice < plan.price, {
    path: ["discountedPrice"],
    message: "Giá khuyến mãi phải thấp hơn giá gốc",
  })

export type SubscriptionPlanFormData = z.infer<typeof subscriptionPlanSchema>
