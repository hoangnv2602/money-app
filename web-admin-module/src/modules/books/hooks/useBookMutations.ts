"use client";

import { useMutation, useQueryClient } from "@tanstack/react-query";
import { toast } from "sonner";
import { booksApi } from "@/modules/books/api";

export function useCreateBook() {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: (data: { name: string; description?: string; price?: number; stock?: number; isDefault?: boolean; isActive?: boolean }) =>
      booksApi.create(data),
    onSuccess: () => {
      toast.success("Book created successfully");
      queryClient.invalidateQueries({ queryKey: ["books"] });
    },
    onError: (error: Error) => {
      toast.error(error.message || "Failed to create book");
    },
  });
}

export function useUpdateBook() {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: ({ id, data }: { id: string; data: { name?: string; description?: string; price?: number; stock?: number; isDefault?: boolean; isActive?: boolean } }) =>
      booksApi.update(id, data),
    onSuccess: () => {
      toast.success("Book updated successfully");
      queryClient.invalidateQueries({ queryKey: ["books"] });
    },
    onError: (error: Error) => {
      toast.error(error.message || "Failed to update book");
    },
  });
}

export function useDeleteBook() {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: (id: string) => booksApi.delete(id),
    onSuccess: () => {
      toast.success("Book deleted successfully");
      queryClient.invalidateQueries({ queryKey: ["books"] });
    },
    onError: (error: Error) => {
      toast.error(error.message || "Failed to delete book");
    },
  });
}