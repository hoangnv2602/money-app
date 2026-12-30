"use client";

import { useForm, useWatch, type Resolver } from "react-hook-form";
import { zodResolver } from "@hookform/resolvers/zod";
import { Dialog, DialogContent, DialogDescription, DialogFooter, DialogHeader, DialogTitle } from "@/shared/ui/dialog";
import { Button } from "@/shared/ui/button";
import { Input } from "@/shared/ui/input";
import { Label } from "@/shared/ui/label";
import { NativeSelect } from "@/shared/ui/native-select";
import { Switch } from "@/shared/ui/switch";
import { CATEGORY_TYPES } from "@/modules/categories/constants";
import type { Category } from "@/modules/categories/types";
import { createCategorySchema, updateCategorySchema, type CreateCategoryFormData, type UpdateCategoryFormData } from "@/modules/categories/schemas";

interface CategoryDialogProps {
  isOpen: boolean;
  onClose: () => void;
  editingCategory: Category | null;
  onSubmit: (data: CreateCategoryFormData | UpdateCategoryFormData) => void;
  isPending: boolean;
}

export function CategoryDialog({ isOpen, onClose, editingCategory, onSubmit, isPending }: CategoryDialogProps) {
  const isEdit = !!editingCategory;

  const form = useForm<CreateCategoryFormData | UpdateCategoryFormData>({
    resolver: zodResolver(isEdit ? updateCategorySchema : createCategorySchema) as Resolver<CreateCategoryFormData | UpdateCategoryFormData>,
    defaultValues: {
      name: editingCategory?.name || "",
      description: editingCategory?.description || "",
      transactionType: editingCategory?.transactionType,
      parentId: editingCategory?.parentId || "",
      isActive: editingCategory?.isActive ?? true,
    },
  });

  const isActive = useWatch({ control: form.control, name: "isActive" });

  const handleSubmit = (data: CreateCategoryFormData | UpdateCategoryFormData) => {
    onSubmit(data);
  };

  return (
    <Dialog open={isOpen} onOpenChange={(open) => !open && onClose()}>
      <DialogContent className="sm:max-w-lg">
        <DialogHeader>
          <DialogTitle>{isEdit ? "Edit Category" : "Add Category"}</DialogTitle>
          <DialogDescription>
            {isEdit ? "Update category details." : "Create a new category."}
          </DialogDescription>
        </DialogHeader>

        <form onSubmit={form.handleSubmit(handleSubmit)} className="space-y-4">
          <div className="space-y-2">
            <Label htmlFor="name">Name</Label>
            <Input
              id="name"
              placeholder="Category name"
              disabled={isPending}
              aria-invalid={!!form.formState.errors.name}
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
              aria-invalid={!!form.formState.errors.description}
              {...form.register("description")}
            />
          </div>

          <div className="space-y-2">
            <Label htmlFor="transactionType">Transaction Type</Label>
            <NativeSelect
              id="transactionType"
              disabled={isPending}
              aria-invalid={!!form.formState.errors.transactionType}
              {...form.register("transactionType", { valueAsNumber: true })}
            >
              <option value="">Select type</option>
              {Object.entries(CATEGORY_TYPES).map(([value, label]) => (
                <option key={value} value={value}>{label}</option>
              ))}
            </NativeSelect>
          </div>

          {isEdit && (
            <div className="flex items-center justify-between rounded-lg border p-4">
              <div className="space-y-0.5">
                <Label htmlFor="isActive">Active Status</Label>
                <p className="text-sm text-muted-foreground">
                  Control whether this category is active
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