"use client";

import { useRouter } from "next/navigation";
import { ArrowLeft } from "lucide-react";
import { Button } from "@/shared/ui/button";
import { useCreateRole } from "@/modules/roles/hooks";
import { usePermissions } from "@/modules/permissions";
import { RoleForm } from "@/modules/roles/components/RoleForm";
import type { RoleFormData } from "@/modules/roles/schemas";

export function CreateRolePage() {
  const router = useRouter();
  const { data: permissionsData } = usePermissions({ pageSize: 100 });
  const permissions = permissionsData?.items ?? [];
  const createRole = useCreateRole();

  const handleSubmit = (data: RoleFormData) => {
    createRole.mutate(data, {
      onSuccess: () => router.push("/roles"),
    });
  };

  return (
    <div className="space-y-6">
      <div className="flex items-center gap-2">
        <Button
          variant="ghost"
          size="icon-sm"
          onClick={() => router.push("/roles")}
          aria-label="Về danh sách vai trò"
        >
          <ArrowLeft className="h-4 w-4" />
        </Button>
        <div>
          <h1 className="text-2xl font-bold">Tạo vai trò</h1>
          <p className="text-sm text-muted-foreground mt-0.5">
            Đặt tên vai trò và chọn quyền.
          </p>
        </div>
      </div>

      <RoleForm
        mode="create"
        permissions={permissions}
        isPending={createRole.isPending}
        onSubmit={handleSubmit}
        onCancel={() => router.push("/roles")}
      />
    </div>
  );
}
