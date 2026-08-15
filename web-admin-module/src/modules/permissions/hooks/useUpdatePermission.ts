"use client";

import { useMutation, useQueryClient } from "@tanstack/react-query";
import { toast } from "sonner";
import { updatePermissionApi } from "@/modules/permissions/api";
import type { UpdatePermissionRequest } from "@/modules/permissions/types";

export function useUpdatePermission() {
  const queryClient = useQueryClient();

  return useMutation({
    mutationFn: ({ id, data }: { id: string; data: UpdatePermissionRequest }) =>
      updatePermissionApi(id, data),
    onSuccess: () => {
      toast.success("Permission updated successfully");
      queryClient.invalidateQueries({ queryKey: ["permissions"] });
    },
    onError: (error: Error) => {
      toast.error(error.message || "Failed to update permission");
    },
  });
}
