"use client";

import { useForm, useWatch, type Resolver } from "react-hook-form";
import { zodResolver } from "@hookform/resolvers/zod";
import { Dialog, DialogContent, DialogDescription, DialogFooter, DialogHeader, DialogTitle } from "@/shared/ui/dialog";
import { Button } from "@/shared/ui/button";
import { Input } from "@/shared/ui/input";
import { Label } from "@/shared/ui/label";
import { Switch } from "@/shared/ui/switch";
import type { Book } from "@/modules/books/types";
import { createBookSchema, updateBookSchema, type CreateBookFormData, type UpdateBookFormData } from "@/modules/books/schemas";

interface BookDialogProps {
  isOpen: boolean;
  onClose: () => void;
  editingBook: Book | null;
  onSubmit: (data: CreateBookFormData | UpdateBookFormData) => void;
  isPending: boolean;
}

export function BookDialog({ isOpen, onClose, editingBook, onSubmit, isPending }: BookDialogProps) {
  const isEdit = !!editingBook;

  const form = useForm<CreateBookFormData | UpdateBookFormData>({
    resolver: zodResolver(isEdit ? updateBookSchema : createBookSchema) as Resolver<CreateBookFormData | UpdateBookFormData>,
    defaultValues: {
      name: editingBook?.name || "",
      description: editingBook?.description || "",
      price: editingBook?.price || 0,
      stock: editingBook?.stock || 0,
      isDefault: editingBook?.isDefault ?? false,
      isActive: editingBook?.isActive ?? true,
    },
  });

  const isActive = useWatch({ control: form.control, name: "isActive" });
  const isDefault = useWatch({ control: form.control, name: "isDefault" });

  const handleSubmit = (data: CreateBookFormData | UpdateBookFormData) => {
    onSubmit(data);
  };

  return (
    <Dialog open={isOpen} onOpenChange={(open) => !open && onClose()}>
      <DialogContent className="sm:max-w-lg">
        <DialogHeader>
          <DialogTitle>{isEdit ? "Edit Book" : "Add Book"}</DialogTitle>
          <DialogDescription>
            {isEdit ? "Update book details." : "Create a new book."}
          </DialogDescription>
        </DialogHeader>

        <form onSubmit={form.handleSubmit(handleSubmit)} className="space-y-4">
          <div className="space-y-2">
            <Label htmlFor="name">Name</Label>
            <Input
              id="name"
              placeholder="Book name"
              disabled={isPending}
              {...form.register("name")}
            />
            {form.formState.errors.name && (
              <p className="text-sm text-destructive">{form.formState.errors.name.message as string}</p>
            )}
          </div>

          <div className="space-y-2">
            <Label htmlFor="description">Description</Label>
            <Input
              id="description"
              placeholder="Optional description"
              disabled={isPending}
              {...form.register("description")}
            />
          </div>

          <div className="grid grid-cols-2 gap-4">
            <div className="space-y-2">
              <Label htmlFor="price">Price</Label>
              <Input
                id="price"
                type="number"
                min="0"
                placeholder="0"
                disabled={isPending}
                {...form.register("price", { valueAsNumber: true })}
              />
            </div>

            <div className="space-y-2">
              <Label htmlFor="stock">Stock</Label>
              <Input
                id="stock"
                type="number"
                min="0"
                placeholder="0"
                disabled={isPending}
                {...form.register("stock", { valueAsNumber: true })}
              />
            </div>
          </div>

          <div className="flex items-center justify-between rounded-lg border p-4">
            <div className="space-y-0.5">
              <Label htmlFor="isDefault">Default Book</Label>
              <p className="text-sm text-muted-foreground">
                This book will be assigned to new users
              </p>
            </div>
            <Switch
              id="isDefault"
              checked={isDefault}
              onCheckedChange={(checked) => form.setValue("isDefault", checked)}
              disabled={isPending}
            />
          </div>

          {isEdit && (
            <div className="flex items-center justify-between rounded-lg border p-4">
              <div className="space-y-0.5">
                <Label htmlFor="isActive">Active Status</Label>
                <p className="text-sm text-muted-foreground">
                  Control whether this book is active
                </p>
              </div>
              <Switch
                id="isActive"
                checked={isActive}
                onCheckedChange={(checked) => form.setValue("isActive", checked)}
                disabled={isPending}
              />
            </div>
          )}

          <DialogFooter>
            <Button variant="outline" onClick={onClose} disabled={isPending}>Cancel</Button>
            <Button type="submit" disabled={isPending}>
              {isPending ? "Saving..." : isEdit ? "Update" : "Create"}
            </Button>
          </DialogFooter>
        </form>
      </DialogContent>
    </Dialog>
  );
}