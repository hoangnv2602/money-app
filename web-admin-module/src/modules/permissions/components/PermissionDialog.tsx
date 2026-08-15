"use client";

import { useEffect } from "react";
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
import type { PermissionDto } from "@/modules/permissions/types";
import {
  createPermissionSchema,
  updatePermissionSchema,
  type CreatePermissionFormData,
  type UpdatePermissionFormData,
} from "@/modules/permissions/schemas";

interface PermissionDialogProps {
  open: boolean;
  onOpenChange: (open: boolean) => void;
  permission?: PermissionDto | null;
  onSubmit: (data: CreatePermissionFormData | UpdatePermissionFormData) => void;
  isPending: boolean;
}

export function PermissionDialog({
  open,
  onOpenChange,
  permission,
  onSubmit,
  isPending,
}: PermissionDialogProps) {
  const isEdit = !!permission;

  const form = useForm<CreatePermissionFormData | UpdatePermissionFormData>({
    resolver: zodResolver(isEdit ? updatePermissionSchema : createPermissionSchema) as Resolver<CreatePermissionFormData | UpdatePermissionFormData>,
    defaultValues: {
      name: permission?.name || "",
      description: permission?.description || "",
      module: permission?.module || "",
      canView: permission?.canView ?? true,
      canCreate: permission?.canCreate ?? true,
      canUpdate: permission?.canUpdate ?? true,
      canDelete: permission?.canDelete ?? true,
    },
  });

  const canCreate = useWatch({ control: form.control, name: "canCreate" });
  const canDelete = useWatch({ control: form.control, name: "canDelete" });
  const canUpdate = useWatch({ control: form.control, name: "canUpdate" });
  const canView = useWatch({ control: form.control, name: "canView" });

  useEffect(() => {
    if (open) {
      form.reset({
        name: permission?.name || "",
        description: permission?.description || "",
        module: permission?.module || "",
        canView: permission?.canView ?? true,
        canCreate: permission?.canCreate ?? true,
        canUpdate: permission?.canUpdate ?? true,
        canDelete: permission?.canDelete ?? true,
      });
    }
  }, [open, permission, form]);

  const handleSubmit = (data: CreatePermissionFormData | UpdatePermissionFormData) => {
    onSubmit(data);
  };

  return (
    <Dialog open={open} onOpenChange={onOpenChange}>
      <DialogContent className="sm:max-w-[500px]">
        <DialogHeader>
          <DialogTitle>
            {isEdit ? "Edit Permission" : "Add New Permission"}
          </DialogTitle>
          <DialogDescription>
            {isEdit
              ? "Update the permission details below."
              : "Fill in the details to create a new permission."}
          </DialogDescription>
        </DialogHeader>

        <form onSubmit={form.handleSubmit(handleSubmit)} className="space-y-4">
          <div className="space-y-2">
            <Label htmlFor="name">Name</Label>
            <Input
              id="name"
              placeholder="e.g., users.view"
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
            <Label htmlFor="module">Module</Label>
            <Input
              id="module"
              placeholder="e.g., users, roles, categories"
              disabled={isPending}
              {...form.register("module")}
            />
            {form.formState.errors.module && (
              <p className="text-sm text-destructive">
                {form.formState.errors.module.message as string}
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
            <div className="grid grid-cols-2 gap-4 rounded-lg border p-4">
              <div className="flex items-center justify-between">
                <Label htmlFor="canView" className="cursor-pointer">
                  Can View
                </Label>
                <Switch
                  id="canView"
                  checked={canView}
                  onCheckedChange={(checked) => form.setValue("canView", checked)}
                  disabled={isPending}
                />
              </div>
              <div className="flex items-center justify-between">
                <Label htmlFor="canCreate" className="cursor-pointer">
                  Can Create
                </Label>
                <Switch
                  id="canCreate"
                  checked={canCreate}
                  onCheckedChange={(checked) => form.setValue("canCreate", checked)}
                  disabled={isPending}
                />
              </div>
              <div className="flex items-center justify-between">
                <Label htmlFor="canUpdate" className="cursor-pointer">
                  Can Update
                </Label>
                <Switch
                  id="canUpdate"
                  checked={canUpdate}
                  onCheckedChange={(checked) => form.setValue("canUpdate", checked)}
                  disabled={isPending}
                />
              </div>
              <div className="flex items-center justify-between">
                <Label htmlFor="canDelete" className="cursor-pointer">
                  Can Delete
                </Label>
                <Switch
                  id="canDelete"
                  checked={canDelete}
                  onCheckedChange={(checked) => form.setValue("canDelete", checked)}
                  disabled={isPending}
                />
              </div>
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
