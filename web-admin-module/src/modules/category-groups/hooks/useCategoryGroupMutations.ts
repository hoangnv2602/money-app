"use client";

import { useMutation, useQueryClient } from "@tanstack/react-query";
import { toast } from "sonner";
import { categoryGroupsApi } from "@/modules/category-groups/api";

export function useCreateCategoryGroup() {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: (data: { name: string }) =>
      categoryGroupsApi.create(data),
    onSuccess: () => {
      toast.success("Đã tạo nhóm danh mục");
      queryClient.invalidateQueries({ queryKey: ["category-groups"] });
    },
    onError: (error: Error) => {
      toast.error(error.message || "Không tạo được nhóm danh mục");
    },
  });
}

export function useUpdateCategoryGroup() {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: ({ id, data }: { id: string; data: { name?: string } }) =>
      categoryGroupsApi.update(id, data),
    onSuccess: () => {
      toast.success("Đã lưu nhóm danh mục");
      queryClient.invalidateQueries({ queryKey: ["category-groups"] });
    },
    onError: (error: Error) => {
      toast.error(error.message || "Không lưu được nhóm danh mục");
    },
  });
}

export function useDeleteCategoryGroup() {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: (id: string) => categoryGroupsApi.delete(id),
    onSuccess: () => {
      toast.success("Đã xoá nhóm danh mục");
      queryClient.invalidateQueries({ queryKey: ["category-groups"] });
    },
    onError: (error: Error) => {
      toast.error(error.message || "Không xoá được nhóm danh mục");
    },
  });
}