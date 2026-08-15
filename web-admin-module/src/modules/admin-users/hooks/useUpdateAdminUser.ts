"use client";

import { useMutation, useQueryClient } from "@tanstack/react-query";
import { toast } from "sonner";
import { updateAdminUserApi } from "@/modules/admin-users/api";
import type { UpdateAdminUserRequest } from "@/modules/admin-users/types";

export function useUpdateAdminUser() {
  const queryClient = useQueryClient();

  return useMutation({
    mutationFn: ({ id, data }: { id: string; data: UpdateAdminUserRequest }) =>
      updateAdminUserApi(id, data),
    onSuccess: () => {
      toast.success("Admin user updated successfully");
      queryClient.invalidateQueries({ queryKey: ["admin-users"] });
    },
    onError: (error: Error) => {
      toast.error(error.message || "Failed to update admin user");
    },
  });
}
