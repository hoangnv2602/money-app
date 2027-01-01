"use client";

import { useQuery, useMutation, useQueryClient } from "@tanstack/react-query";
import { toast } from "sonner";
import { subscriptionPlansApi } from "@/modules/subscription-plans/api";

export function useSubscriptionPlans() {
  return useQuery({
    queryKey: ["subscription-plans"],
    queryFn: () => subscriptionPlansApi.getAll(),
  });
}

export function useCreateSubscriptionPlan() {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: (data: unknown) => subscriptionPlansApi.create(data),
    onSuccess: () => {
      toast.success("Đã tạo gói");
      queryClient.invalidateQueries({ queryKey: ["subscription-plans"] });
    },
    onError: (error: Error) => {
      toast.error(error.message || "Không tạo được gói");
    },
  });
}

export function useUpdateSubscriptionPlan() {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: ({ id, data }: { id: string; data: unknown }) =>
      subscriptionPlansApi.update(id, data),
    onSuccess: () => {
      toast.success("Đã lưu gói");
      queryClient.invalidateQueries({ queryKey: ["subscription-plans"] });
    },
    onError: (error: Error) => {
      toast.error(error.message || "Không lưu được gói");
    },
  });
}

export function useDeleteSubscriptionPlan() {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: (id: string) => subscriptionPlansApi.delete(id),
    onSuccess: () => {
      toast.success("Đã xoá gói");
      queryClient.invalidateQueries({ queryKey: ["subscription-plans"] });
    },
    onError: (error: Error) => {
      toast.error(error.message || "Không xoá được gói");
    },
  });
}