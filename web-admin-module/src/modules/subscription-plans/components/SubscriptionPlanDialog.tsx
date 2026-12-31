"use client"

import { zodResolver } from "@hookform/resolvers/zod"
import { Controller, useForm } from "react-hook-form"
import { subscriptionPlanSchema, type SubscriptionPlanFormData } from "@/modules/subscription-plans/schemas"
import type { SubscriptionPlanDto } from "@/modules/subscription-plans/types"
import { Button } from "@/shared/ui/button"
import { Dialog, DialogContent, DialogDescription, DialogFooter, DialogHeader, DialogTitle } from "@/shared/ui/dialog"
import { Input } from "@/shared/ui/input"
import { Label } from "@/shared/ui/label"
import { Switch } from "@/shared/ui/switch"

interface SubscriptionPlanDialogProps {
  open: boolean
  onOpenChange: (open: boolean) => void
  plan?: SubscriptionPlanDto | null
  onSubmit: (data: SubscriptionPlanFormData) => void
  isPending: boolean
}

const NUMBERS = [
  { name: "price", label: "Price (VND)", hint: null },
  { name: "discountedPrice", label: "Sale price (VND)", hint: "What customers pay. Leave empty for no sale." },
  { name: "durationDays", label: "Duration (days)", hint: null },
  { name: "maxDevices", label: "Device limit", hint: "Devices signed in at the same time." },
] as const

export function SubscriptionPlanDialog({ open, onOpenChange, plan, onSubmit, isPending }: SubscriptionPlanDialogProps) {
  return (
    <Dialog open={open} onOpenChange={onOpenChange}>
      <DialogContent className="sm:max-w-lg">
        <DialogHeader>
          <DialogTitle>{plan ? "Edit Subscription Plan" : "Create Subscription Plan"}</DialogTitle>
          <DialogDescription>
            {plan
              ? "Price changes only affect new orders."
              : "Fill in the details to create a new subscription plan."}
          </DialogDescription>
        </DialogHeader>
        {/* Form nằm trong DialogContent để mỗi lần mở là dựng lại: defaultValues chỉ được đọc lần đầu. */}
        <PlanForm plan={plan} onSubmit={onSubmit} onCancel={() => onOpenChange(false)} isPending={isPending} />
      </DialogContent>
    </Dialog>
  )
}

function PlanForm({
  plan,
  onSubmit,
  onCancel,
  isPending,
}: Pick<SubscriptionPlanDialogProps, "plan" | "onSubmit" | "isPending"> & { onCancel: () => void }) {
  const { register, control, handleSubmit, formState } = useForm<SubscriptionPlanFormData>({
    resolver: zodResolver(subscriptionPlanSchema),
    defaultValues: {
      name: plan?.name ?? "",
      description: plan?.description ?? "",
      price: plan?.price ?? 0,
      discountedPrice: plan?.discountedPrice ?? null,
      durationDays: plan?.durationDays ?? 30,
      maxDevices: plan?.maxDevices ?? 5,
      isActive: plan?.isActive ?? true,
    },
  })
  const { errors } = formState

  return (
    <form noValidate onSubmit={handleSubmit(onSubmit)} className="space-y-4">
      <div className="space-y-2">
        <Label htmlFor="name">Plan Name</Label>
        <Input id="name" disabled={isPending} aria-invalid={!!errors.name} {...register("name")} />
        {errors.name && <p className="text-sm text-destructive">{errors.name.message}</p>}
      </div>

      <div className="space-y-2">
        <Label htmlFor="description">Description</Label>
        <Input id="description" disabled={isPending} {...register("description")} />
      </div>

      <div className="grid grid-cols-2 gap-4">
        {NUMBERS.map(({ name, label, hint }) => (
          <div key={name} className="space-y-2">
            <Label htmlFor={name}>{label}</Label>
            <Input
              id={name}
              type="number"
              min="0"
              disabled={isPending}
              aria-invalid={!!errors[name]}
              {...register(name, {
                setValueAs: (value) => (value === "" || value === null ? (name === "discountedPrice" ? null : undefined) : Number(value)),
              })}
            />
            {errors[name] ? (
              <p className="text-sm text-destructive">{errors[name].message}</p>
            ) : (
              hint && <p className="text-xs text-muted-foreground">{hint}</p>
            )}
          </div>
        ))}
      </div>

      {plan && (
        <div className="flex items-center justify-between rounded-lg border p-4">
          <div className="space-y-0.5">
            <Label htmlFor="isActive">Active Status</Label>
            <p className="text-sm text-muted-foreground">Inactive plans won&apos;t be available for subscription</p>
          </div>
          <Controller
            control={control}
            name="isActive"
            render={({ field }) => (
              <Switch id="isActive" checked={field.value} onCheckedChange={field.onChange} disabled={isPending} />
            )}
          />
        </div>
      )}

      <DialogFooter>
        <Button type="button" variant="outline" onClick={onCancel} disabled={isPending}>
          Cancel
        </Button>
        <Button type="submit" disabled={isPending}>
          {isPending ? "Saving..." : plan ? "Update" : "Create"}
        </Button>
      </DialogFooter>
    </form>
  )
}
