"use client";

import { useForm, useWatch, type Resolver } from "react-hook-form";
import { zodResolver } from "@hookform/resolvers/zod";
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
} from "@/shared/ui/dialog";
import { Button } from "@/shared/ui/button";
import { Input } from "@/shared/ui/input";
import { Label } from "@/shared/ui/label";
import { Switch } from "@/shared/ui/switch";
import type { SubscriptionPlanDto } from "@/modules/subscription-plans/types";
import {
  createSubscriptionPlanSchema,
  updateSubscriptionPlanSchema,
  type CreateSubscriptionPlanFormData,
  type UpdateSubscriptionPlanFormData,
} from "@/modules/subscription-plans/schemas";

interface SubscriptionPlanDialogProps {
  open: boolean;
  onOpenChange: (open: boolean) => void;
  plan?: SubscriptionPlanDto | null;
  onSubmit: (data: CreateSubscriptionPlanFormData | UpdateSubscriptionPlanFormData) => void;
  isPending: boolean;
}

export function SubscriptionPlanDialog({
  open,
  onOpenChange,
  plan,
  onSubmit,
  isPending,
}: SubscriptionPlanDialogProps) {
  const isEdit = !!plan;

  const form = useForm<CreateSubscriptionPlanFormData | UpdateSubscriptionPlanFormData>({
    resolver: zodResolver(isEdit ? updateSubscriptionPlanSchema : createSubscriptionPlanSchema) as Resolver<CreateSubscriptionPlanFormData | UpdateSubscriptionPlanFormData>,
    defaultValues: {
      name: plan?.name || "",
      description: plan?.description || "",
      price: plan?.price || 0,
      durationDays: plan?.durationDays || 30,
      features: plan?.features || [],
      isActive: plan?.isActive ?? true,
      isDefault: plan?.isDefault ?? false,
    },
  });

  const isActive = useWatch({ control: form.control, name: "isActive" });
  const isDefault = useWatch({ control: form.control, name: "isDefault" });

  const handleSubmit = (data: CreateSubscriptionPlanFormData | UpdateSubscriptionPlanFormData) => {
    onSubmit(data);
  };

  return (
    <Dialog open={open} onOpenChange={onOpenChange}>
      <DialogContent className="sm:max-w-lg">
        <DialogHeader>
          <DialogTitle>
            {isEdit ? "Edit Subscription Plan" : "Create Subscription Plan"}
          </DialogTitle>
          <DialogDescription>
            {isEdit
              ? "Update the subscription plan details."
              : "Fill in the details to create a new subscription plan."}
          </DialogDescription>
        </DialogHeader>

        <form onSubmit={form.handleSubmit(handleSubmit)} className="space-y-4">
          <div className="space-y-2">
            <Label htmlFor="name">Plan Name</Label>
            <Input
              id="name"
              placeholder="Premium Monthly"
              disabled={isPending}
              aria-invalid={!!form.formState.errors.name}
              {...form.register("name")}
            />
            {form.formState.errors.name && (
              <p className="text-sm text-destructive">{form.formState.errors.name.message as string}</p>
            )}
          </div>

          <div className="space-y-2">
            <Label htmlFor="description">Description</Label>
            <Input
              id="description"
              placeholder="Full access to all features"
              disabled={isPending}
              aria-invalid={!!form.formState.errors.description}
              {...form.register("description")}
            />
          </div>

          <div className="grid grid-cols-2 gap-4">
            <div className="space-y-2">
              <Label htmlFor="price">Price (VND)</Label>
              <Input
                id="price"
                type="number"
                min="0"
                placeholder="99000"
                disabled={isPending}
                aria-invalid={!!form.formState.errors.price}
                {...form.register("price", { valueAsNumber: true })}
              />
              {form.formState.errors.price && (
                <p className="text-sm text-destructive">{form.formState.errors.price.message as string}</p>
              )}
            </div>

            <div className="space-y-2">
              <Label htmlFor="durationDays">Duration (days)</Label>
              <Input
                id="durationDays"
                type="number"
                min="1"
                placeholder="30"
                disabled={isPending}
                aria-invalid={!!form.formState.errors.durationDays}
                {...form.register("durationDays", { valueAsNumber: true })}
              />
              {form.formState.errors.durationDays && (
                <p className="text-sm text-destructive">{form.formState.errors.durationDays.message as string}</p>
              )}
            </div>
          </div>

          <div className="flex items-center justify-between rounded-lg border p-4">
            <div className="space-y-0.5">
              <Label htmlFor="isDefault">Default Plan</Label>
              <p className="text-sm text-muted-foreground">
                This plan will be assigned to new users
              </p>
            </div>
            <Switch
              id="isDefault"
              checked={isDefault}
              onCheckedChange={(checked) => form.setValue("isDefault", checked)}
              disabled={isPending}
            />
          </div>

          <div className="flex items-center justify-between rounded-lg border p-4">
            <div className="space-y-0.5">
              <Label htmlFor="isActive">Active Status</Label>
              <p className="text-sm text-muted-foreground">
                Inactive plans won&apos;t be available for subscription
              </p>
            </div>
            <Switch
              id="isActive"
              checked={isActive}
              onCheckedChange={(checked) => form.setValue("isActive", checked)}
              disabled={isPending}
            />
          </div>

          <DialogFooter>
            <Button type="button" variant="outline" onClick={() => onOpenChange(false)} disabled={isPending}>
              Cancel
            </Button>
            <Button type="submit" disabled={isPending}>
              {isPending ? "Saving..." : isEdit ? "Update" : "Create"}
            </Button>
          </DialogFooter>
        </form>
      </DialogContent>
    </Dialog>
  );
}