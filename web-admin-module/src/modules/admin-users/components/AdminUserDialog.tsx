"use client";

import { useEffect } from "react";
import { useForm, useWatch, type Resolver } from "react-hook-form";
import { zodResolver } from "@hookform/resolvers/zod";
import { Eye, EyeOff } from "lucide-react";
import { useState } from "react";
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
import type { AdminUserDto } from "@/modules/admin-users/types";
import type { RoleDto } from "@/modules/roles/types";
import type { CreateAdminUserFormData, UpdateAdminUserFormData } from "@/modules/admin-users/schemas";
import { createAdminUserSchema, updateAdminUserSchema } from "@/modules/admin-users/schemas";

interface AdminUserDialogProps {
  open: boolean;
  onOpenChange: (open: boolean) => void;
  user?: AdminUserDto | null;
  roles: RoleDto[];
  onSubmit: (data: CreateAdminUserFormData | UpdateAdminUserFormData) => void;
  isPending: boolean;
}

export function AdminUserDialog({
  open,
  onOpenChange,
  user,
  roles,
  onSubmit,
  isPending,
}: AdminUserDialogProps) {
  const isEdit = !!user;
  const [showPassword, setShowPassword] = useState(false);

  const form = useForm<CreateAdminUserFormData | UpdateAdminUserFormData>({
    resolver: zodResolver(isEdit ? updateAdminUserSchema : createAdminUserSchema) as Resolver<CreateAdminUserFormData | UpdateAdminUserFormData>,
    defaultValues: {
      email: user?.email || "",
      password: "",
      fullName: user?.fullName || "",
      phoneNumber: user?.phoneNumber || "",
      roleId: user?.roleId || "",
      isActive: user?.isActive ?? true,
    },
  });

  const isActive = useWatch({ control: form.control, name: "isActive" });

  useEffect(() => {
    if (open) {
      form.reset({
        email: user?.email || "",
        password: "",
        fullName: user?.fullName || "",
        phoneNumber: user?.phoneNumber || "",
        roleId: user?.roleId || "",
        isActive: user?.isActive ?? true,
      });
    }
  }, [open, user, form]);

  // `password` only exists on the create branch of the union, so narrow instead of casting
  const errors = form.formState.errors;
  const passwordError = "password" in errors ? errors.password?.message : undefined;

  const handleSubmit = (data: CreateAdminUserFormData | UpdateAdminUserFormData) => {
    onSubmit(data);
  };

  return (
    <Dialog open={open} onOpenChange={onOpenChange}>
      <DialogContent className="sm:max-w-[500px]">
        <DialogHeader>
          <DialogTitle>
            {isEdit ? "Edit Admin User" : "Add New Admin User"}
          </DialogTitle>
          <DialogDescription>
            {isEdit
              ? "Update the admin user details below."
              : "Fill in the details to create a new admin user."}
          </DialogDescription>
        </DialogHeader>

        <form onSubmit={form.handleSubmit(handleSubmit)} className="space-y-4">
          <div className="space-y-2">
            <Label htmlFor="fullName">Full Name</Label>
            <Input
              id="fullName"
              placeholder="Nguyen Van A"
              disabled={isPending}
              {...form.register("fullName")}
            />
            {form.formState.errors.fullName && (
              <p className="text-sm text-destructive">
                {form.formState.errors.fullName.message as string}
              </p>
            )}
          </div>

          <div className="space-y-2">
            <Label htmlFor="email">Email</Label>
            <Input
              id="email"
              type="email"
              placeholder="admin@example.com"
              disabled={isPending}
              {...form.register("email")}
            />
            {form.formState.errors.email && (
              <p className="text-sm text-destructive">
                {form.formState.errors.email.message as string}
              </p>
            )}
          </div>

          {!isEdit && (
            <div className="space-y-2">
              <Label htmlFor="password">Password</Label>
              <div className="relative">
                <Input
                  id="password"
                  type={showPassword ? "text" : "password"}
                  placeholder="••••••••"
                  disabled={isPending}
                  className="pr-10"
                  {...form.register("password")}
                />
                <button
                  type="button"
                  onClick={() => setShowPassword(!showPassword)}
                  className="absolute right-3 top-1/2 -translate-y-1/2 text-gray-400 hover:text-gray-600"
                >
                  {showPassword ? <EyeOff className="h-4 w-4" /> : <Eye className="h-4 w-4" />}
                </button>
              </div>
              {passwordError && (
                <p className="text-sm text-destructive">{passwordError}</p>
              )}
            </div>
          )}

          <div className="space-y-2">
            <Label htmlFor="phoneNumber">Phone Number</Label>
            <Input
              id="phoneNumber"
              type="tel"
              placeholder="0912345678"
              disabled={isPending}
              {...form.register("phoneNumber")}
            />
          </div>

          <div className="space-y-2">
            <Label htmlFor="roleId">Role</Label>
            <select
              id="roleId"
              disabled={isPending}
              {...form.register("roleId")}
              className="flex h-10 w-full rounded-md border border-input bg-background px-3 py-2 text-sm ring-offset-background file:border-0 file:bg-transparent file:text-sm file:font-medium placeholder:text-muted-foreground focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring focus-visible:ring-offset-2 disabled:cursor-not-allowed disabled:opacity-50"
            >
              <option value="">Select a role</option>
              {roles.map((role) => (
                <option key={role.id} value={role.id}>
                  {role.name}
                </option>
              ))}
            </select>
          </div>

          {isEdit && (
            <div className="flex items-center justify-between rounded-lg border p-4">
              <div className="space-y-0.5">
                <Label htmlFor="isActive">Active Status</Label>
                <p className="text-sm text-muted-foreground">
                  Control whether this user can login
                </p>
              </div>
              <Switch
                id="isActive"
                checked={isActive}
                onCheckedChange={(checked) => form.setValue("isActive", checked)}
                disabled={isPending}
              />
            </div>
          )}

          <DialogFooter>
            <Button
              type="button"
              variant="outline"
              onClick={() => onOpenChange(false)}
              disabled={isPending}
            >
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
