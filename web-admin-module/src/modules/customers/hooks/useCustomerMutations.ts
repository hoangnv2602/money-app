"use client";

import { useMutation, useQueryClient } from "@tanstack/react-query";
import { toast } from "sonner";
import { customersApi } from "@/modules/customers/api";

export function useCreateCustomer() {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: (data: { fullName: string; email: string; phoneNumber?: string; isActive?: boolean }) =>
      customersApi.create(data),
    onSuccess: () => {
      toast.success("Đã tạo khách hàng");
      queryClient.invalidateQueries({ queryKey: ["customers"] });
    },
    onError: (error: Error) => {
      toast.error(error.message || "Không tạo được khách hàng");
    },
  });
}

export function useUpdateCustomer() {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: ({ id, data }: { id: string; data: { fullName?: string; email?: string; phoneNumber?: string; isActive?: boolean } }) =>
      customersApi.update(id, data),
    onSuccess: () => {
      toast.success("Đã lưu khách hàng");
      queryClient.invalidateQueries({ queryKey: ["customers"] });
    },
    onError: (error: Error) => {
      toast.error(error.message || "Không lưu được khách hàng");
    },
  });
}

export function useDeleteCustomer() {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: (id: string) => customersApi.delete(id),
    onSuccess: () => {
      toast.success("Đã xoá khách hàng");
      queryClient.invalidateQueries({ queryKey: ["customers"] });
    },
    onError: (error: Error) => {
      toast.error(error.message || "Không xoá được khách hàng");
    },
  });
}