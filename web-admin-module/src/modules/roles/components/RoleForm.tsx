"use client";

import { useEffect } from "react";
import { useForm, type Resolver } from "react-hook-form";
import { zodResolver } from "@hookform/resolvers/zod";
import { Check } from "lucide-react";
import { Button } from "@/shared/ui/button";
import { Input } from "@/shared/ui/input";
import { Label } from "@/shared/ui/label";
import {
  Card,
  CardContent,
  CardDescription,
  CardHeader,
  CardTitle,
} from "@/shared/ui/card";
import type { PermissionDto } from "@/modules/permissions/types";
import type { RoleDto } from "@/modules/roles/types";
import {
  createRoleSchema,
  updateRoleSchema,
  type RoleType,
} from "@/modules/roles/schemas";
import type {
  CreateRoleFormData,
  UpdateRoleFormData,
} from "@/modules/roles/schemas";

export interface RoleFormProps {
  mode: "create" | "edit";
  initialData?: RoleDto | null;
  permissions: PermissionDto[];
  isPending: boolean;
  onSubmit: (data: CreateRoleFormData | UpdateRoleFormData) => void;
  onCancel: () => void;
}

export function RoleForm({
  mode,
  initialData,
  permissions,
  isPending,
  onSubmit,
  onCancel,
}: RoleFormProps) {
  const isEdit = mode === "edit";

  const form = useForm<CreateRoleFormData | UpdateRoleFormData>({
    resolver: zodResolver(isEdit ? updateRoleSchema : createRoleSchema) as Resolver<
      CreateRoleFormData | UpdateRoleFormData
    >,
    defaultValues: {
      name: initialData?.name || "",
      description: initialData?.description || "",
      type: (initialData?.type as RoleType | undefined) ?? "Custom",
      permissionIds: initialData?.permissions?.map((p) => p.id) || [],
    },
  });

  useEffect(() => {
    form.reset({
      name: initialData?.name || "",
      description: initialData?.description || "",
      type: (initialData?.type as RoleType | undefined) ?? "Custom",
      permissionIds: initialData?.permissions?.map((p) => p.id) || [],
    });
  }, [form, initialData]);

  const selectedType = form.watch("type") || "Custom";
  const isAllAccess = selectedType === "All";
  const selectedPermissionIds = form.watch("permissionIds") || [];

  const togglePermission = (permId: string) => {
    if (isAllAccess) return;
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

  const handleSelectAllInModule = (_moduleName: string, permIds: string[]) => {
    if (isAllAccess) return;
    const current = form.getValues("permissionIds") || [];
    const allSelected = permIds.every((id) => current.includes(id));
    const next = allSelected
      ? current.filter((id) => !permIds.includes(id))
      : Array.from(new Set([...current, ...permIds]));
    form.setValue("permissionIds", next);
  };

  const handleTypeChange = (next: RoleType) => {
    form.setValue("type", next);
    // Khi chuyển sang All, xoá selection cho gọn — backend cũng sẽ ignore.
    if (next === "All") form.setValue("permissionIds", []);
  };

  const groupedPermissions = permissions.reduce(
    (acc, perm) => {
      const moduleName = perm.module || "Other";
      if (!acc[moduleName]) acc[moduleName] = [];
      acc[moduleName].push(perm);
      return acc;
    },
    {} as Record<string, PermissionDto[]>
  );

  return (
    <form onSubmit={form.handleSubmit(onSubmit)} className="space-y-6">
      <Card>
        <CardHeader>
          <CardTitle>Role details</CardTitle>
          <CardDescription>
            Name, description, and access type visible to admins.
          </CardDescription>
        </CardHeader>
        <CardContent className="space-y-4">
          <div className="space-y-2">
            <Label htmlFor="name">Name</Label>
            <Input
              id="name"
              placeholder="e.g., Support, Manager"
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

          <div className="space-y-2">
            <Label htmlFor="type">Access type</Label>
            <select
              id="type"
              disabled={isPending}
              value={selectedType}
              onChange={(e) => handleTypeChange(e.target.value as RoleType)}
              className="flex h-9 w-full rounded-md border border-input bg-transparent px-3 py-1 text-sm shadow-sm focus-visible:outline-none focus-visible:ring-1 focus-visible:ring-ring disabled:cursor-not-allowed disabled:opacity-50"
            >
              <option value="Custom">
                Custom — grants only the permissions you pick below
              </option>
              <option value="All">
                All access — bypasses all permission checks
              </option>
            </select>
          </div>
        </CardContent>
      </Card>

      {!isAllAccess && (
      <Card>
        <CardHeader>
          <CardTitle>Permissions</CardTitle>
          <CardDescription>
            {isEdit
              ? "Toggle the permissions granted to this role."
              : "Pick at least one permission."}
          </CardDescription>
        </CardHeader>
        <CardContent className="space-y-4">
          {form.formState.errors.permissionIds && (
            <p className="text-sm text-destructive">
              {form.formState.errors.permissionIds.message as string}
            </p>
          )}

          <div className="space-y-4">
            {Object.entries(groupedPermissions).map(([module, perms]) => {
              const permIds = perms.map((p) => p.id);
              const allSelected = permIds.every((id) =>
                selectedPermissionIds.includes(id)
              );
              return (
                <div key={module} className="rounded-lg border">
                  <div className="flex items-center justify-between border-b bg-muted/40 px-3 py-2">
                    <h4 className="text-xs font-semibold uppercase tracking-wide text-muted-foreground">
                      {module}
                    </h4>
                    <Button
                      type="button"
                      variant="ghost"
                      size="sm"
                      onClick={() => handleSelectAllInModule(module, permIds)}
                      disabled={isPending}
                    >
                      {allSelected ? "Unselect all" : "Select all"}
                    </Button>
                  </div>
                  <div className="grid grid-cols-1 gap-1 p-3 md:grid-cols-2">
                    {perms.map((perm) => {
                      const isSelected = selectedPermissionIds.includes(perm.id);
                      return (
                        <button
                          key={perm.id}
                          type="button"
                          onClick={() => togglePermission(perm.id)}
                          disabled={isPending}
                          className={`flex items-center gap-2 rounded-md border px-3 py-2 text-left text-sm transition-colors ${
                            isSelected
                              ? "border-primary bg-primary/10 text-primary"
                              : "border-border hover:bg-muted"
                          }`}
                        >
                          <div
                            className={`flex h-4 w-4 shrink-0 items-center justify-center rounded border ${
                              isSelected
                                ? "border-primary bg-primary text-primary-foreground"
                                : "border-muted-foreground"
                            }`}
                          >
                            {isSelected && <Check className="h-3 w-3" />}
                          </div>
                          <div className="flex flex-col">
                            <span className="font-medium">{perm.displayName}</span>
                            <span className="font-mono text-xs text-muted-foreground">
                              {perm.name}
                            </span>
                          </div>
                        </button>
                      );
                    })}
                  </div>
                </div>
              );
            })}
          </div>
        </CardContent>
      </Card>
      )}

      <div className="flex items-center justify-end gap-2">
        <Button type="button" variant="outline" onClick={onCancel} disabled={isPending}>
          Cancel
        </Button>
        <Button type="submit" disabled={isPending}>
          {isPending ? "Saving..." : isEdit ? "Update role" : "Create role"}
        </Button>
      </div>
    </form>
  );
}
