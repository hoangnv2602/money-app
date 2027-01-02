"use client";

import { useMutation, useQueryClient } from "@tanstack/react-query";
import { toast } from "sonner";
import { customersApi } from "@/modules/customers/api";
import type { UpdateCustomerFormData } from "@/modules/customers/schemas";
import type { Customer } from "@/modules/customers/types";

export function useCreateCustomer() {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: (data: { fullName: string; email: string; phoneNumber?: string; password: string }) =>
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
    // Khoá tài khoản đi đường riêng vì API không nhận trạng thái trong phần sửa hồ sơ.
    mutationFn: async ({ customer, data }: { customer: Customer; data: UpdateCustomerFormData }) => {
      const { isActive, fullName, phoneNumber } = data;
      const saved = await customersApi.update(customer.id, { fullName, phoneNumber });
      return isActive === undefined || isActive === customer.isActive ? saved : customersApi.setStatus(customer.id, isActive);
    },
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