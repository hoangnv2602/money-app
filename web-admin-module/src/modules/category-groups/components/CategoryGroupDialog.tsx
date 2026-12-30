"use client";

import { useForm, type Resolver } from "react-hook-form";
import { zodResolver } from "@hookform/resolvers/zod";
import { Dialog, DialogContent, DialogDescription, DialogFooter, DialogHeader, DialogTitle } from "@/shared/ui/dialog";
import { Button } from "@/shared/ui/button";
import { Input } from "@/shared/ui/input";
import { Label } from "@/shared/ui/label";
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
    },
  });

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