"use client";

import { useMutation, useQueryClient } from "@tanstack/react-query";
import { toast } from "sonner";
import { createPermissionApi } from "@/modules/permissions/api";
import type { CreatePermissionRequest } from "@/modules/permissions/types";

export function useCreatePermission() {
  const queryClient = useQueryClient();

  return useMutation({
    mutationFn: (data: CreatePermissionRequest) => createPermissionApi(data),
    onSuccess: () => {
      toast.success("Permission created successfully");
      queryClient.invalidateQueries({ queryKey: ["permissions"] });
    },
    onError: (error: Error) => {
      toast.error(error.message || "Failed to create permission");
    },
  });
}
