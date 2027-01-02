"use client";

import { useMutation, useQueryClient } from "@tanstack/react-query";
import { toast } from "sonner";
import { categoriesApi } from "@/modules/categories/api";
import { iconColor } from "@/modules/categories/categoryLook";
import type { CategoryFormData } from "@/modules/categories/schemas";

const NO_PARENT = "00000000-0000-0000-0000-000000000000";

export function useCreateCategory() {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: ({ name, icon, transactionType, categoryGroupId, parentCategoryId }: CategoryFormData) =>
      categoriesApi.create({ name, icon, transactionType, categoryGroupId, color: iconColor(icon), parentCategoryId: parentCategoryId || null }),
    onSuccess: () => {
      toast.success("Đã tạo danh mục");
      queryClient.invalidateQueries({ queryKey: ["categories"] });
    },
    onError: (error: Error) => {
      toast.error(error.message || "Không tạo được danh mục");
    },
  });
}

export function useUpdateCategory() {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: ({ id, data: { name, icon, isActive, parentCategoryId } }: { id: string; data: CategoryFormData }) =>
      // API hiểu null là giữ nguyên, nên bỏ cha phải gửi id toàn số 0.
      categoriesApi.update(id, { name, icon, isActive, color: iconColor(icon), parentCategoryId: parentCategoryId || NO_PARENT }),
    onSuccess: () => {
      toast.success("Đã lưu danh mục");
      queryClient.invalidateQueries({ queryKey: ["categories"] });
    },
    onError: (error: Error) => {
      toast.error(error.message || "Không lưu được danh mục");
    },
  });
}

export function useDeleteCategory() {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: (id: string) => categoriesApi.delete(id),
    onSuccess: () => {
      toast.success("Đã xoá danh mục");
      queryClient.invalidateQueries({ queryKey: ["categories"] });
    },
    onError: (error: Error) => {
      toast.error(error.message || "Không xoá được danh mục");
    },
  });
}