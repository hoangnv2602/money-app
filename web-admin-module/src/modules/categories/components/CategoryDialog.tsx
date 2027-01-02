"use client";

import { useState } from "react";
import { useForm, useWatch } from "react-hook-form";
import { zodResolver } from "@hookform/resolvers/zod";
import { Dialog, DialogContent, DialogDescription, DialogFooter, DialogHeader, DialogTitle } from "@/shared/ui/dialog";
import { Button } from "@/shared/ui/button";
import { Input } from "@/shared/ui/input";
import { Label } from "@/shared/ui/label";
import { NativeSelect } from "@/shared/ui/native-select";
import { Switch } from "@/shared/ui/switch";
import { useCategoryGroups } from "@/modules/category-groups";
import { CATEGORY_TYPES } from "@/modules/categories/constants";
import { categoryLook, guessIcon } from "@/modules/categories/categoryLook";
import type { Category } from "@/modules/categories/types";
import { categorySchema, type CategoryFormData } from "@/modules/categories/schemas";
import { CategoryIcon } from "./CategoryIcon";
import { CategoryIconPicker } from "./CategoryIconPicker";

interface CategoryDialogProps {
  isOpen: boolean;
  onClose: () => void;
  editingCategory: Category | null;
  categories: Category[];
  onSubmit: (data: CategoryFormData) => void;
  isPending: boolean;
}

export function CategoryDialog({ isOpen, ...form }: CategoryDialogProps) {
  return (
    <Dialog open={isOpen} onOpenChange={(open) => !open && form.onClose()}>
      <DialogContent className="max-h-[calc(100dvh-2rem)] overflow-y-auto sm:max-w-lg">
        {/* Form nằm trong DialogContent để mỗi lần mở là dựng lại: defaultValues chỉ được đọc lần đầu. */}
        <CategoryForm {...form} />
      </DialogContent>
    </Dialog>
  );
}

function CategoryForm({ onClose, editingCategory, categories, onSubmit, isPending }: Omit<CategoryDialogProps, "isOpen">) {
  const isEdit = !!editingCategory;
  const { data: groups } = useCategoryGroups();
  const [isPicking, setIsPicking] = useState(false);
  const [hasPicked, setHasPicked] = useState(isEdit);

  const { register, control, handleSubmit, setValue, formState: { errors } } = useForm<CategoryFormData>({
    resolver: zodResolver(categorySchema),
    defaultValues: {
      name: editingCategory?.name ?? "",
      icon: categoryLook(editingCategory?.name, editingCategory?.icon).icon,
      transactionType: editingCategory?.transactionType ?? 2,
      categoryGroupId: editingCategory?.categoryGroupId ?? "",
      parentCategoryId: editingCategory?.parentCategoryId ?? "",
      isActive: editingCategory?.isActive ?? true,
    },
  });
  const [icon, type, groupId, isActive] = useWatch({ control, name: ["icon", "transactionType", "categoryGroupId", "isActive"] });

  // Chỉ có hai cấp, và danh mục con phải cùng nhóm, cùng loại với cha.
  const hasChildren = categories.some((c) => c.parentCategoryId === editingCategory?.id);
  const parents = categories.filter(
    (c) => !c.parentCategoryId && c.id !== editingCategory?.id && c.categoryGroupId === groupId && c.transactionType === type
  );

  return (
    <>
      <DialogHeader>
        <DialogTitle>{isEdit ? "Sửa danh mục" : "Thêm danh mục"}</DialogTitle>
        <DialogDescription>Danh mục có sẵn, mọi người dùng đều thấy.</DialogDescription>
      </DialogHeader>

      <form onSubmit={handleSubmit(onSubmit)} className="space-y-4">
        <div className="space-y-2">
          <Label htmlFor="name">Tên</Label>
          <div className="flex items-center gap-3">
            <button
              type="button"
              aria-label="Chọn icon"
              aria-expanded={isPicking}
              aria-controls="category-icons"
              onClick={() => setIsPicking(!isPicking)}
              className="rounded-full outline-none focus-visible:ring-2 focus-visible:ring-ring"
            >
              <CategoryIcon icon={icon} />
            </button>
            <Input
              id="name"
              placeholder="Tên danh mục"
              disabled={isPending}
              aria-invalid={!!errors.name}
              {...register("name", {
                onChange: (event) => {
                  if (!hasPicked) setValue("icon", guessIcon(event.target.value) ?? "category");
                },
              })}
            />
          </div>
          {errors.name && <p className="text-sm text-destructive">{errors.name.message}</p>}
          {isPicking && (
            <CategoryIconPicker
              id="category-icons"
              icon={icon}
              onPick={(name) => {
                setValue("icon", name);
                setHasPicked(true);
                setIsPicking(false);
              }}
            />
          )}
        </div>

        <div className="space-y-2">
          <Label htmlFor="transactionType">Loại giao dịch</Label>
          <NativeSelect
            id="transactionType"
            disabled={isPending || isEdit}
            aria-invalid={!!errors.transactionType}
            {...register("transactionType", { setValueAs: Number, onChange: () => setValue("parentCategoryId", "") })}
          >
            {Object.entries(CATEGORY_TYPES).map(([value, label]) => (
              <option key={value} value={value}>{label}</option>
            ))}
          </NativeSelect>
        </div>

        <div className="space-y-2">
          <Label htmlFor="categoryGroupId">Nhóm</Label>
          {/* `key` để ô chọn nhận đúng giá trị khi danh sách nhóm về sau form. */}
          <NativeSelect
            key={groups ? "ready" : "loading"}
            id="categoryGroupId"
            disabled={isPending || isEdit}
            aria-invalid={!!errors.categoryGroupId}
            {...register("categoryGroupId", { onChange: () => setValue("parentCategoryId", "") })}
          >
            <option value="">Chọn nhóm</option>
            {groups?.items.map((group) => (
              <option key={group.id} value={group.id}>{group.name}</option>
            ))}
          </NativeSelect>
          {errors.categoryGroupId && <p className="text-sm text-destructive">{errors.categoryGroupId.message}</p>}
          {isEdit && <p className="text-sm text-muted-foreground">Loại và nhóm không đổi được sau khi tạo.</p>}
        </div>

        {!hasChildren && parents.length > 0 && (
          <div className="space-y-2">
            <Label htmlFor="parentCategoryId">Danh mục cha</Label>
            <NativeSelect id="parentCategoryId" disabled={isPending} {...register("parentCategoryId")}>
              <option value="">Không có</option>
              {parents.map((parent) => (
                <option key={parent.id} value={parent.id}>{parent.name}</option>
              ))}
            </NativeSelect>
          </div>
        )}

        {isEdit && (
          <div className="flex items-center justify-between rounded-lg border p-4">
            <div className="space-y-0.5">
              <Label htmlFor="isActive">Đang hoạt động</Label>
              <p className="text-sm text-muted-foreground">Tắt thì danh mục không hiện để chọn nữa</p>
            </div>
            <Switch id="isActive" checked={isActive} onCheckedChange={(checked) => setValue("isActive", checked)} disabled={isPending} />
          </div>
        )}

        <DialogFooter>
          <Button type="button" variant="outline" onClick={onClose} disabled={isPending}>Huỷ</Button>
          <Button type="submit" disabled={isPending}>
            {isPending ? "Đang lưu…" : isEdit ? "Lưu" : "Thêm"}
          </Button>
        </DialogFooter>
      </form>
    </>
  );
}
