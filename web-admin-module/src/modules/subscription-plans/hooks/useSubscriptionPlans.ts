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
      toast.success("Subscription plan created");
      queryClient.invalidateQueries({ queryKey: ["subscription-plans"] });
    },
    onError: (error: Error) => {
      toast.error(error.message || "Failed to create plan");
    },
  });
}

export function useUpdateSubscriptionPlan() {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: ({ id, data }: { id: string; data: unknown }) =>
      subscriptionPlansApi.update(id, data),
    onSuccess: () => {
      toast.success("Subscription plan updated");
      queryClient.invalidateQueries({ queryKey: ["subscription-plans"] });
    },
    onError: (error: Error) => {
      toast.error(error.message || "Failed to update plan");
    },
  });
}

export function useDeleteSubscriptionPlan() {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: (id: string) => subscriptionPlansApi.delete(id),
    onSuccess: () => {
      toast.success("Subscription plan deleted");
      queryClient.invalidateQueries({ queryKey: ["subscription-plans"] });
    },
    onError: (error: Error) => {
      toast.error(error.message || "Failed to delete plan");
    },
  });
}