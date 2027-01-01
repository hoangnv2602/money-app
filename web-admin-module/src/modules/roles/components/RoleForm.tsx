"use client";

import { useEffect } from "react";
import { useForm, useWatch } from "react-hook-form";
import { zodResolver } from "@hookform/resolvers/zod";
import { Check } from "lucide-react";
import { Button } from "@/shared/ui/button";
import { Input } from "@/shared/ui/input";
import { Label } from "@/shared/ui/label";
import { NativeSelect } from "@/shared/ui/native-select";
import {
  Card,
  CardContent,
  CardDescription,
  CardHeader,
  CardTitle,
} from "@/shared/ui/card";
import { moduleLabel, type PermissionDto } from "@/modules/permissions";
import type { RoleDto, RoleType } from "@/modules/roles/types";
import { roleFormSchema, type RoleFormData } from "@/modules/roles/schemas";

export interface RoleFormProps {
  mode: "create" | "edit";
  initialData?: RoleDto | null;
  permissions: PermissionDto[];
  isPending: boolean;
  onSubmit: (data: RoleFormData) => void;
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

  const form = useForm<RoleFormData>({
    resolver: zodResolver(roleFormSchema),
    defaultValues: {
      name: initialData?.name || "",
      description: initialData?.description || "",
      type: initialData?.type ?? "Custom",
      permissionIds: initialData?.permissions?.map((p) => p.id) || [],
    },
  });

  useEffect(() => {
    form.reset({
      name: initialData?.name || "",
      description: initialData?.description || "",
      type: initialData?.type ?? "Custom",
      permissionIds: initialData?.permissions?.map((p) => p.id) || [],
    });
  }, [form, initialData]);

  // useWatch chứ không form.watch(): watch() trả về hàm mà React Compiler không memo
  // hoá được, nên component bị bỏ khỏi tối ưu hoá.
  const selectedType = useWatch({ control: form.control, name: "type" });
  const isAllAccess = selectedType === "All";
  const selectedPermissionIds = useWatch({
    control: form.control,
    name: "permissionIds",
  });

  const togglePermission = (permId: string) => {
    if (isAllAccess) return;
    const current = form.getValues("permissionIds");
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
    const current = form.getValues("permissionIds");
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
      const moduleName = perm.module || "Khác";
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
          <CardTitle>Thông tin vai trò</CardTitle>
          <CardDescription>
            Tên, mô tả và phạm vi quyền.
          </CardDescription>
        </CardHeader>
        <CardContent className="space-y-4">
          <div className="space-y-2">
            <Label htmlFor="name">Tên</Label>
            <Input
              id="name"
              placeholder="Ví dụ: Chăm sóc khách hàng"
              disabled={isPending}
              aria-invalid={!!form.formState.errors.name}
              {...form.register("name")}
            />
            {form.formState.errors.name && (
              <p className="text-sm text-destructive">
                {form.formState.errors.name.message as string}
              </p>
            )}
          </div>

          <div className="space-y-2">
            <Label htmlFor="description">Mô tả</Label>
            <Input
              id="description"
              placeholder="Không bắt buộc"
              disabled={isPending}
              aria-invalid={!!form.formState.errors.description}
              {...form.register("description")}
            />
          </div>

          <div className="space-y-2">
            <Label htmlFor="type">Phạm vi quyền</Label>
            <NativeSelect
              id="type"
              disabled={isPending}
              value={selectedType}
              onChange={(e) => handleTypeChange(e.target.value as RoleType)}
            >
              <option value="Custom">
                Tự chọn: chỉ có những quyền chọn bên dưới
              </option>
              <option value="All">
                Toàn quyền: làm được mọi việc
              </option>
            </NativeSelect>
          </div>
        </CardContent>
      </Card>

      {!isAllAccess && (
      <Card>
        <CardHeader>
          <CardTitle>Quyền</CardTitle>
          <CardDescription>
            {isEdit
              ? "Bật hoặc tắt quyền của vai trò này."
              : "Chọn ít nhất một quyền."}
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
                      {moduleLabel(module)}
                    </h4>
                    <Button
                      type="button"
                      variant="ghost"
                      size="sm"
                      onClick={() => handleSelectAllInModule(module, permIds)}
                      disabled={isPending}
                    >
                      {allSelected ? "Bỏ chọn tất cả" : "Chọn tất cả"}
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
          Huỷ
        </Button>
        <Button type="submit" disabled={isPending}>
          {isPending ? "Đang lưu…" : isEdit ? "Lưu vai trò" : "Tạo vai trò"}
        </Button>
      </div>
    </form>
  );
}
