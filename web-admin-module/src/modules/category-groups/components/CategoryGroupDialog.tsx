"use client";

import { useForm, useWatch, type Resolver } from "react-hook-form";
import { zodResolver } from "@hookform/resolvers/zod";
import { Dialog, DialogContent, DialogDescription, DialogFooter, DialogHeader, DialogTitle } from "@/shared/ui/dialog";
import { Button } from "@/shared/ui/button";
import { Input } from "@/shared/ui/input";
import { Label } from "@/shared/ui/label";
import { Switch } from "@/shared/ui/switch";
import type { CategoryGroup } from "@/modules/category-groups/types";
import { createCategoryGroupSchema, updateCategoryGroupSchema, type CreateCategoryGroupFormData, type UpdateCategoryGroupFormData } from "@/modules/category-groups/schemas";

interface CategoryGroupDialogProps {
  isOpen: boolean;
  onClose: () => void;
  editingGroup: CategoryGroup | null;
  onSubmit: (data: CreateCategoryGroupFormData | UpdateCategoryGroupFormData) => void;
  isPending: boolean;
}

export function CategoryGroupDialog({ isOpen, onClose, editingGroup, onSubmit, isPending }: CategoryGroupDialogProps) {
  const isEdit = !!editingGroup;

  const form = useForm<CreateCategoryGroupFormData | UpdateCategoryGroupFormData>({
    resolver: zodResolver(isEdit ? updateCategoryGroupSchema : createCategoryGroupSchema) as Resolver<CreateCategoryGroupFormData | UpdateCategoryGroupFormData>,
    defaultValues: {
      name: editingGroup?.name || "",
      description: editingGroup?.description || "",
      isActive: editingGroup?.isActive ?? true,
    },
  });

  const isActive = useWatch({ control: form.control, name: "isActive" });

  const handleSubmit = (data: CreateCategoryGroupFormData | UpdateCategoryGroupFormData) => {
    onSubmit(data);
  };

  return (
    <Dialog open={isOpen} onOpenChange={(open) => !open && onClose()}>
      <DialogContent className="sm:max-w-lg">
        <DialogHeader>
          <DialogTitle>{isEdit ? "Edit Category Group" : "Add Category Group"}</DialogTitle>
          <DialogDescription>
            {isEdit ? "Update category group details." : "Create a new category group."}
          </DialogDescription>
        </DialogHeader>

        <form onSubmit={form.handleSubmit(handleSubmit)} className="space-y-4">
          <div className="space-y-2">
            <Label htmlFor="name">Name</Label>
            <Input
              id="name"
              placeholder="Category group name"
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

          {isEdit && (
            <div className="flex items-center justify-between rounded-lg border p-4">
              <div className="space-y-0.5">
                <Label htmlFor="isActive">Active Status</Label>
                <p className="text-sm text-muted-foreground">
                  Control whether this category group is active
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