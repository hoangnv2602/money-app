"use client";

import { useQuery, useMutation, useQueryClient } from "@tanstack/react-query";
import { toast } from "sonner";
import { categoryGroupsApi } from "@/modules/category-groups/api";
import type { UpdateCategoryGroupFormData } from "@/modules/category-groups/schemas";

export function useCategoryGroups(params?: { page?: number; pageSize?: number; search?: string }) {
  return useQuery({
    queryKey: ["category-groups", params],
    queryFn: () => categoryGroupsApi.getAll(params),
  });
}

export function useDeleteCategoryGroup() {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: (id: string) => categoryGroupsApi.delete(id),
    onSuccess: () => {
      toast.success("Category group deleted");
      queryClient.invalidateQueries({ queryKey: ["category-groups"] });
    },
    onError: (error: Error) => {
      toast.error(error.message);
    },
  });
}

export function useUpdateCategoryGroup() {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: ({ id, data }: { id: string; data: UpdateCategoryGroupFormData }) =>
      categoryGroupsApi.update(id, data),
    onSuccess: () => {
      toast.success("Category group updated");
      queryClient.invalidateQueries({ queryKey: ["category-groups"] });
    },
    onError: (error: Error) => {
      toast.error(error.message);
    },
  });
}