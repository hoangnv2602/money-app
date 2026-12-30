"use client";

import { useMutation, useQueryClient } from "@tanstack/react-query";
import { toast } from "sonner";
import { currenciesApi } from "@/modules/currencies/api";
import type { CreateCurrencyFormData, UpdateCurrencyFormData } from "@/modules/currencies/schemas";

export function useCreateCurrency() {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: (data: CreateCurrencyFormData) => currenciesApi.create(data),
    onSuccess: () => {
      toast.success("Đã thêm đơn vị tiền tệ");
      queryClient.invalidateQueries({ queryKey: ["currencies"] });
    },
    onError: (error: Error) => {
      toast.error(error.message || "Không thêm được đơn vị tiền tệ");
    },
  });
}

export function useUpdateCurrency() {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: ({ id, data }: { id: string; data: UpdateCurrencyFormData }) => currenciesApi.update(id, data),
    onSuccess: () => {
      toast.success("Đã cập nhật đơn vị tiền tệ");
      queryClient.invalidateQueries({ queryKey: ["currencies"] });
    },
    onError: (error: Error) => {
      toast.error(error.message || "Không cập nhật được đơn vị tiền tệ");
    },
  });
}

export function useDeleteCurrency() {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: (id: string) => currenciesApi.delete(id),
    onSuccess: () => {
      toast.success("Đã xoá đơn vị tiền tệ");
      queryClient.invalidateQueries({ queryKey: ["currencies"] });
    },
    onError: (error: Error) => {
      toast.error(error.message || "Không xoá được đơn vị tiền tệ");
    },
  });
}
