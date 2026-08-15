"use client";

import { useMutation, useQueryClient } from "@tanstack/react-query";
import { toast } from "sonner";
import { categoryGroupsApi } from "@/modules/category-groups/api";

export function useCreateCategoryGroup() {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: (data: { name: string; description?: string; isActive?: boolean }) =>
      categoryGroupsApi.create(data),
    onSuccess: () => {
      toast.success("Category group created successfully");
      queryClient.invalidateQueries({ queryKey: ["category-groups"] });
    },
    onError: (error: Error) => {
      toast.error(error.message || "Failed to create category group");
    },
  });
}

export function useUpdateCategoryGroup() {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: ({ id, data }: { id: string; data: { name?: string; description?: string; isActive?: boolean } }) =>
      categoryGroupsApi.update(id, data),
    onSuccess: () => {
      toast.success("Category group updated successfully");
      queryClient.invalidateQueries({ queryKey: ["category-groups"] });
    },
    onError: (error: Error) => {
      toast.error(error.message || "Failed to update category group");
    },
  });
}

export function useDeleteCategoryGroup() {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: (id: string) => categoryGroupsApi.delete(id),
    onSuccess: () => {
      toast.success("Category group deleted successfully");
      queryClient.invalidateQueries({ queryKey: ["category-groups"] });
    },
    onError: (error: Error) => {
      toast.error(error.message || "Failed to delete category group");
    },
  });
}