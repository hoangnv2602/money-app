"use client";

import { useMutation, useQueryClient } from "@tanstack/react-query";
import { toast } from "sonner";
import type { UpdateAdminUserRequest } from "@/modules/admin-users/types";
import { adminUsersApi } from "@/modules/admin-users/api";

export function useUpdateAdminUser() {
  const queryClient = useQueryClient();

  return useMutation({
    mutationFn: ({ id, data }: { id: string; data: UpdateAdminUserRequest }) =>
      adminUsersApi.update(id, data),
    onSuccess: () => {
      toast.success("Đã lưu tài khoản quản trị");
      queryClient.invalidateQueries({ queryKey: ["admin-users"] });
    },
    onError: (error: Error) => {
      toast.error(error.message || "Không lưu được tài khoản quản trị");
    },
  });
}
