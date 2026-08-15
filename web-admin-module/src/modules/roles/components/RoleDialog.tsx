"use client";

import { useEffect } from "react";
import { useForm, useWatch, type Resolver } from "react-hook-form";
import { zodResolver } from "@hookform/resolvers/zod";
import { Check } from "lucide-react";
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
import type { RoleDto } from "@/modules/roles/types";
import type { PermissionDto } from "@/modules/permissions/types";
import type { CreateRoleFormData, UpdateRoleFormData } from "@/modules/roles/schemas";
import { createRoleSchema, updateRoleSchema } from "@/modules/roles/schemas";

interface RoleDialogProps {
  open: boolean;
  onOpenChange: (open: boolean) => void;
  role?: RoleDto | null;
  permissions: PermissionDto[];
  onSubmit: (data: CreateRoleFormData | UpdateRoleFormData) => void;
  isPending: boolean;
}

export function RoleDialog({
  open,
  onOpenChange,
  role,
  permissions,
  onSubmit,
  isPending,
}: RoleDialogProps) {
  const isEdit = !!role;

  const form = useForm<CreateRoleFormData | UpdateRoleFormData>({
    resolver: zodResolver(isEdit ? updateRoleSchema : createRoleSchema) as Resolver<CreateRoleFormData | UpdateRoleFormData>,
    defaultValues: {
      name: role?.name || "",
      description: role?.description || "",
      permissionIds: role?.permissions?.map((p) => p.id) || [],
    },
  });

  const permissionIds = useWatch({ control: form.control, name: "permissionIds" });

  useEffect(() => {
    if (open) {
      form.reset({
        name: role?.name || "",
        description: role?.description || "",
        permissionIds: role?.permissions?.map((p) => p.id) || [],
      });
    }
  }, [open, role, form]);

  const selectedPermissionIds = permissionIds || [];

  const togglePermission = (permId: string) => {
    const current = form.getValues("permissionIds") || [];
    if (current.includes(permId)) {
      form.setValue(
        "permissionIds",
        current.filter((id) => id !== permId)
      );
    } else {
      form.setValue("permissionIds", [...current, permId]);
    }
  };

  const handleSubmit = (data: CreateRoleFormData | UpdateRoleFormData) => {
    onSubmit(data);
  };

  // Group permissions by module
  const groupedPermissions = permissions.reduce((acc, perm) => {
    const moduleName = perm.module || "Other";
    if (!acc[moduleName]) acc[moduleName] = [];
    acc[moduleName].push(perm);
    return acc;
  }, {} as Record<string, PermissionDto[]>);

  return (
    <Dialog open={open} onOpenChange={onOpenChange}>
      <DialogContent className="sm:max-w-[600px] max-h-[80vh] overflow-y-auto">
        <DialogHeader>
          <DialogTitle>
            {isEdit ? "Edit Role" : "Add New Role"}
          </DialogTitle>
          <DialogDescription>
            {isEdit
              ? "Update the role details and permissions below."
              : "Fill in the details to create a new role."}
          </DialogDescription>
        </DialogHeader>

        <form onSubmit={form.handleSubmit(handleSubmit)} className="space-y-4">
          <div className="space-y-2">
            <Label htmlFor="name">Name</Label>
            <Input
              id="name"
              placeholder="e.g., Admin, Editor, Viewer"
              disabled={isPending}
              {...form.register("name")}
            />
            {form.formState.errors.name && (
              <p className="text-sm text-destructive">
                {form.formState.errors.name.message as string}
              </p>
            )}
          </div>

          <div className="space-y-2">
            <Label htmlFor="description">Description</Label>
            <Input
              id="description"
              placeholder="Optional description"
              disabled={isPending}
              {...form.register("description")}
            />
          </div>

          <div className="space-y-3">
            <Label>Permissions</Label>
            {form.formState.errors.permissionIds && (
              <p className="text-sm text-destructive">
                {form.formState.errors.permissionIds.message as string}
              </p>
            )}

            <div className="rounded-lg border p-4 space-y-4">
              {Object.entries(groupedPermissions).map(([module, perms]) => (
                <div key={module}>
                  <h4 className="text-sm font-medium mb-2 text-muted-foreground uppercase">
                    {module}
                  </h4>
                  <div className="grid grid-cols-2 gap-2">
                    {perms.map((perm) => {
                      const isSelected = selectedPermissionIds.includes(perm.id);
                      return (
                        <button
                          key={perm.id}
                          type="button"
                          onClick={() => togglePermission(perm.id)}
                          className={`flex items-center gap-2 rounded-md border px-3 py-2 text-sm transition-colors ${
                            isSelected
                              ? "border-primary bg-primary/10 text-primary"
                              : "border-border hover:bg-muted"
                          }`}
                        >
                          <div
                            className={`flex h-4 w-4 items-center justify-center rounded border ${
                              isSelected
                                ? "border-primary bg-primary text-primary-foreground"
                                : "border-muted-foreground"
                            }`}
                          >
                            {isSelected && <Check className="h-3 w-3" />}
                          </div>
                          <span className="truncate">{perm.name}</span>
                        </button>
                      );
                    })}
                  </div>
                </div>
              ))}
            </div>
          </div>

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
