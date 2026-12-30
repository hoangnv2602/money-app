"use client";

import { useMutation, useQueryClient } from "@tanstack/react-query";
import { toast } from "sonner";
import type { CreateAdminUserRequest } from "@/modules/admin-users/types";
import { adminUsersApi } from "@/modules/admin-users/api";

export function useCreateAdminUser() {
  const queryClient = useQueryClient();

  return useMutation({
    mutationFn: (data: CreateAdminUserRequest) => adminUsersApi.create(data),
    onSuccess: () => {
      toast.success("Admin user created successfully");
      queryClient.invalidateQueries({ queryKey: ["admin-users"] });
    },
    onError: (error: Error) => {
      toast.error(error.message || "Failed to create admin user");
    },
  });
}
