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
          <DialogTitle>{isEdit ? "Sửa nhóm danh mục" : "Thêm nhóm danh mục"}</DialogTitle>
          <DialogDescription>
            {isEdit ? "Sửa thông tin nhóm danh mục." : "Tạo nhóm danh mục mới."}
          </DialogDescription>
        </DialogHeader>

        <form onSubmit={form.handleSubmit(handleSubmit)} className="space-y-4">
          <div className="space-y-2">
            <Label htmlFor="name">Tên</Label>
            <Input
              id="name"
              placeholder="Tên nhóm danh mục"
              disabled={isPending}
              aria-invalid={!!form.formState.errors.name}
              {...form.register("name")}
            />
            {form.formState.errors.name && (
              <p className="text-sm text-destructive">{form.formState.errors.name.message as string}</p>
            )}
          </div>

          <DialogFooter>
            <Button variant="outline" onClick={onClose} disabled={isPending}>Huỷ</Button>
            <Button type="submit" disabled={isPending}>
              {isPending ? "Đang lưu…" : isEdit ? "Lưu" : "Thêm"}
            </Button>
          </DialogFooter>
        </form>
      </DialogContent>
    </Dialog>
  );
}