"use client";

import { useForm, useWatch, type Resolver } from "react-hook-form";
import { zodResolver } from "@hookform/resolvers/zod";
import { Dialog, DialogContent, DialogDescription, DialogFooter, DialogHeader, DialogTitle } from "@/shared/ui/dialog";
import { Button } from "@/shared/ui/button";
import { Input } from "@/shared/ui/input";
import { Label } from "@/shared/ui/label";
import { Switch } from "@/shared/ui/switch";
import type { Currency } from "@/modules/currencies/types";
import {
  createCurrencySchema,
  updateCurrencySchema,
  type CreateCurrencyFormData,
  type UpdateCurrencyFormData,
} from "@/modules/currencies/schemas";

interface CurrencyDialogProps {
  isOpen: boolean;
  onClose: () => void;
  editingCurrency: Currency | null;
  onSubmit: (data: CreateCurrencyFormData | UpdateCurrencyFormData) => void;
  isPending: boolean;
}

export function CurrencyDialog({ isOpen, ...form }: CurrencyDialogProps) {
  return (
    <Dialog open={isOpen} onOpenChange={(open) => !open && form.onClose()}>
      <DialogContent className="sm:max-w-lg">
        {/* Form nằm trong DialogContent để mỗi lần mở là dựng lại: defaultValues chỉ được đọc lần đầu. */}
        <CurrencyForm {...form} />
      </DialogContent>
    </Dialog>
  );
}

function CurrencyForm({ onClose, editingCurrency, onSubmit, isPending }: Omit<CurrencyDialogProps, "isOpen">) {
  const isEdit = !!editingCurrency;

  const form = useForm<CreateCurrencyFormData | UpdateCurrencyFormData>({
    resolver: zodResolver(isEdit ? updateCurrencySchema : createCurrencySchema) as Resolver<
      CreateCurrencyFormData | UpdateCurrencyFormData
    >,
    defaultValues: {
      code: editingCurrency?.code ?? "",
      name: editingCurrency?.name ?? "",
      symbol: editingCurrency?.symbol ?? "",
      sortOrder: editingCurrency?.sortOrder ?? undefined,
      isActive: editingCurrency?.isActive ?? true,
    } as CreateCurrencyFormData,
  });

  const isActive = useWatch({ control: form.control, name: "isActive" as keyof UpdateCurrencyFormData });

  const handleSubmit = (data: CreateCurrencyFormData | UpdateCurrencyFormData) => {
    onSubmit(data);
  };

  return (
    <>
      <DialogHeader>
        <DialogTitle>{isEdit ? "Sửa đơn vị tiền tệ" : "Thêm đơn vị tiền tệ"}</DialogTitle>
        <DialogDescription>
          {isEdit
            ? "Cập nhật tên, ký hiệu hoặc trạng thái hiển thị."
            : "Đơn vị mới sẽ hiện trong bảng chọn khi người dùng tạo ví."}
        </DialogDescription>
      </DialogHeader>

      <form onSubmit={form.handleSubmit(handleSubmit)} className="space-y-4">
        <div className="space-y-2">
          <Label htmlFor="code">Mã (ISO)</Label>
          <Input
            id="code"
            placeholder="VD: VND"
            disabled={isPending || isEdit}
            aria-invalid={!!("code" in form.formState.errors && form.formState.errors.code)}
            {...form.register("code" as keyof CreateCurrencyFormData)}
          />
          {isEdit && (
            <p className="text-sm text-muted-foreground">
              Không đổi được sau khi tạo — ví và ngân sách đã lưu đang trỏ theo mã này.
            </p>
          )}
          {"code" in form.formState.errors && form.formState.errors.code && (
            <p className="text-sm text-destructive">{form.formState.errors.code.message as string}</p>
          )}
        </div>

        <div className="space-y-2">
          <Label htmlFor="name">Tên hiển thị</Label>
          <Input
            id="name"
            placeholder="VD: Việt Nam Đồng"
            disabled={isPending}
            aria-invalid={!!form.formState.errors.name}
            {...form.register("name")}
          />
          {form.formState.errors.name && (
            <p className="text-sm text-destructive">{form.formState.errors.name.message as string}</p>
          )}
        </div>

        <div className="space-y-2">
          <Label htmlFor="symbol">Ký hiệu</Label>
          <Input
            id="symbol"
            placeholder="VD: ₫"
            disabled={isPending}
            aria-invalid={!!form.formState.errors.symbol}
            {...form.register("symbol")}
          />
          {form.formState.errors.symbol && (
            <p className="text-sm text-destructive">{form.formState.errors.symbol.message as string}</p>
          )}
        </div>

        <div className="space-y-2">
          <Label htmlFor="sortOrder">Thứ tự hiển thị</Label>
          <Input
            id="sortOrder"
            type="number"
            placeholder="Số nhỏ hơn hiện trước"
            disabled={isPending}
            {...form.register("sortOrder", { setValueAs: (value) => (value === "" || value == null ? undefined : Number(value)) })}
          />
        </div>

        {isEdit && (
          <div className="flex items-center justify-between rounded-lg border p-4">
            <div className="space-y-0.5">
              <Label htmlFor="isActive">Đang bật</Label>
              <p className="text-sm text-muted-foreground">
                Tắt thì không còn hiện trong bảng chọn khi tạo ví mới, ví đã tạo vẫn dùng bình thường.
              </p>
            </div>
            <Switch
              id="isActive"
              checked={isActive as boolean}
              onCheckedChange={(checked) => form.setValue("isActive" as keyof UpdateCurrencyFormData, checked)}
              disabled={isPending}
            />
          </div>
        )}

        <DialogFooter>
          <Button type="button" variant="outline" onClick={onClose} disabled={isPending}>
            Huỷ
          </Button>
          <Button type="submit" disabled={isPending}>
            {isPending ? "Đang lưu..." : isEdit ? "Cập nhật" : "Thêm"}
          </Button>
        </DialogFooter>
      </form>
    </>
  );
}
