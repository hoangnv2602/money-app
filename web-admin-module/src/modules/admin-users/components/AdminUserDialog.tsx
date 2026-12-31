"use client";

import { useEffect } from "react";
import { useForm, useWatch } from "react-hook-form";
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
import { NativeSelect } from "@/shared/ui/native-select";
import { Switch } from "@/shared/ui/switch";
import type { AdminUserDto } from "@/modules/admin-users/types";
import type { RoleDto } from "@/modules/roles";
import {
  createAdminUserSchema,
  updateAdminUserSchema,
  type AdminUserFormData,
} from "@/modules/admin-users/schemas";

interface AdminUserDialogProps {
  open: boolean;
  onOpenChange: (open: boolean) => void;
  user?: AdminUserDto | null;
  roles: RoleDto[];
  onSubmit: (data: AdminUserFormData) => void;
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

  const form = useForm<AdminUserFormData>({
    resolver: zodResolver(isEdit ? updateAdminUserSchema : createAdminUserSchema),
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

  const passwordError = form.formState.errors.password?.message;

  const handleSubmit = (data: AdminUserFormData) => {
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
              aria-invalid={!!form.formState.errors.fullName}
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
              aria-invalid={!!form.formState.errors.email}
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
                  aria-invalid={!!form.formState.errors.password}
                  {...form.register("password")}
                />
                <button
                  type="button"
                  onClick={() => setShowPassword(!showPassword)}
                  className="absolute right-3 top-1/2 -translate-y-1/2 text-muted-foreground hover:text-foreground"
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
              aria-invalid={!!form.formState.errors.phoneNumber}
              {...form.register("phoneNumber")}
            />
          </div>

          <div className="space-y-2">
            <Label htmlFor="roleId">Role</Label>
            <NativeSelect
              id="roleId"
              disabled={isPending}
              aria-invalid={!!form.formState.errors.roleId}
              {...form.register("roleId")}
            >
              <option value="">Select a role</option>
              {roles.map((role) => (
                <option key={role.id} value={role.id}>
                  {role.name}
                </option>
              ))}
            </NativeSelect>
            {form.formState.errors.roleId && (
              <p className="text-sm text-destructive">
                {form.formState.errors.roleId.message as string}
              </p>
            )}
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
