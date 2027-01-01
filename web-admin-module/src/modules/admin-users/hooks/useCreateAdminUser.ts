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
      toast.success("Đã tạo tài khoản quản trị");
      queryClient.invalidateQueries({ queryKey: ["admin-users"] });
    },
    onError: (error: Error) => {
      toast.error(error.message || "Không tạo được tài khoản quản trị");
    },
  });
}
