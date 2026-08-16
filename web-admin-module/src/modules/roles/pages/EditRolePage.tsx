"use client";

import { use } from "react";
import { useRouter } from "next/navigation";
import { ArrowLeft } from "lucide-react";
import { Button } from "@/shared/ui/button";
import { useRole, useUpdateRole } from "@/modules/roles/hooks";
import { usePermissions } from "@/modules/permissions/hooks";
import { RoleForm } from "@/modules/roles/components/RoleForm";
import type { UpdateRoleFormData } from "@/modules/roles/schemas";

interface EditRolePageProps {
  params: Promise<{ id: string }>;
}

export function EditRolePage({ params }: EditRolePageProps) {
  const { id } = use(params);
  const router = useRouter();

  const { data: role, isLoading, error } = useRole(id);
  const { data: permissionsData } = usePermissions({ pageSize: 100 });
  const permissions = permissionsData?.items ?? [];
  const updateRole = useUpdateRole();

  const handleSubmit = (data: UpdateRoleFormData) => {
    updateRole.mutate(
      { id, data },
      { onSuccess: () => router.push("/roles") }
    );
  };

  if (error) {
    return (
      <div className="flex items-center justify-center h-64 text-destructive">
        Failed to load role: {error.message}
      </div>
    );
  }

  return (
    <div className="space-y-6">
      <div className="flex items-center gap-2">
        <Button
          variant="ghost"
          size="icon-sm"
          onClick={() => router.push("/roles")}
          aria-label="Back to roles"
        >
          <ArrowLeft className="h-4 w-4" />
        </Button>
        <div>
          <h1 className="text-2xl font-semibold">Edit role</h1>
          <p className="text-sm text-muted-foreground mt-0.5">
            {isLoading ? "Loading..." : role?.name}
          </p>
        </div>
      </div>

      {isLoading || !role ? (
        <div className="flex items-center justify-center h-64">
          <div className="animate-spin rounded-full h-8 w-8 border-b-2 border-primary" />
        </div>
      ) : (
        <RoleForm
          mode="edit"
          initialData={role}
          permissions={permissions}
          isPending={updateRole.isPending}
          onSubmit={handleSubmit}
          onCancel={() => router.push("/roles")}
        />
      )}
    </div>
  );
}
