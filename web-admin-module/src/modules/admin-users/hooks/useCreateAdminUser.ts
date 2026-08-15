"use client";

import { useMutation, useQueryClient } from "@tanstack/react-query";
import { toast } from "sonner";
import { createAdminUserApi } from "@/modules/admin-users/api";
import type { CreateAdminUserRequest } from "@/modules/admin-users/types";

export function useCreateAdminUser() {
  const queryClient = useQueryClient();

  return useMutation({
    mutationFn: (data: CreateAdminUserRequest) => createAdminUserApi(data),
    onSuccess: () => {
      toast.success("Admin user created successfully");
      queryClient.invalidateQueries({ queryKey: ["admin-users"] });
    },
    onError: (error: Error) => {
      toast.error(error.message || "Failed to create admin user");
    },
  });
}
