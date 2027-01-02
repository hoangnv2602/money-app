export interface SubscriptionPlanDto {
  id: string
  name: string
  description?: string | null
  price: number
  discountedPrice?: number | null
  durationDays: number
  maxDevices: number
  googlePlayProductId?: string | null
  isActive: boolean
}
