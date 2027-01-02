"use client";

import { useForm, useWatch, type Resolver } from "react-hook-form";
import { zodResolver } from "@hookform/resolvers/zod";
import { Dialog, DialogContent, DialogDescription, DialogFooter, DialogHeader, DialogTitle } from "@/shared/ui/dialog";
import { Button } from "@/shared/ui/button";
import { Input } from "@/shared/ui/input";
import { Label } from "@/shared/ui/label";
import { Switch } from "@/shared/ui/switch";
import type { Customer } from "@/modules/customers/types";
import { createCustomerSchema, updateCustomerSchema, type CreateCustomerFormData, type UpdateCustomerFormData } from "@/modules/customers/schemas";

interface CustomerDialogProps {
  isOpen: boolean;
  onClose: () => void;
  editingCustomer: Customer | null;
  onSubmit: (data: CreateCustomerFormData | UpdateCustomerFormData) => void;
  isPending: boolean;
}

export function CustomerDialog({ isOpen, ...form }: CustomerDialogProps) {
  return (
    <Dialog open={isOpen} onOpenChange={(open) => !open && form.onClose()}>
      <DialogContent>
        {/* Form nằm trong DialogContent để mỗi lần mở là dựng lại: defaultValues chỉ được đọc lần đầu. */}
        <CustomerForm {...form} />
      </DialogContent>
    </Dialog>
  );
}

function CustomerForm({ onClose, editingCustomer, onSubmit, isPending }: Omit<CustomerDialogProps, "isOpen">) {
  const isEdit = !!editingCustomer;

  const form = useForm<CreateCustomerFormData | UpdateCustomerFormData>({
    resolver: zodResolver(isEdit ? updateCustomerSchema : createCustomerSchema) as Resolver<CreateCustomerFormData | UpdateCustomerFormData>,
    defaultValues: {
      fullName: editingCustomer?.fullName || "",
      email: editingCustomer?.email || "",
      phoneNumber: editingCustomer?.phoneNumber || "",
      ...(!isEdit && { password: "" }),
      isActive: editingCustomer?.isActive ?? true,
    },
  });

  const isActive = useWatch({ control: form.control, name: "isActive" });

  const handleSubmit = (data: CreateCustomerFormData | UpdateCustomerFormData) => {
    onSubmit(data);
  };

  return (
    <>
      <DialogHeader>
        <DialogTitle>{isEdit ? "Sửa khách hàng" : "Thêm khách hàng"}</DialogTitle>
        <DialogDescription>
          {isEdit ? "Sửa thông tin khách hàng." : "Nhập thông tin khách hàng."}
        </DialogDescription>
      </DialogHeader>

      <form onSubmit={form.handleSubmit(handleSubmit)} className="space-y-4">
        <div className="space-y-2">
          <Label htmlFor="fullName">Họ tên</Label>
          <Input
            id="fullName"
            placeholder="Nguyễn Văn A"
            disabled={isPending}
            aria-invalid={!!form.formState.errors.fullName}
            {...form.register("fullName")}
          />
          {form.formState.errors.fullName && (
            <p className="text-sm text-destructive">{form.formState.errors.fullName.message as string}</p>
          )}
        </div>

        <div className="space-y-2">
          <Label htmlFor="email">Email</Label>
          <Input
            id="email"
            type="email"
            placeholder="customer@example.com"
            disabled={isPending || isEdit}
            aria-invalid={!!form.formState.errors.email}
            {...form.register("email")}
          />
          {form.formState.errors.email && (
            <p className="text-sm text-destructive">{form.formState.errors.email.message as string}</p>
          )}
        </div>

        {!isEdit && (
          <div className="space-y-2">
            <Label htmlFor="password">Mật khẩu</Label>
            <Input
              id="password"
              type="password"
              autoComplete="new-password"
              placeholder="Ít nhất 6 ký tự"
              disabled={isPending}
              aria-invalid={"password" in form.formState.errors}
              {...form.register("password")}
            />
            {"password" in form.formState.errors && (
              <p className="text-sm text-destructive">{form.formState.errors.password?.message}</p>
            )}
          </div>
        )}

        <div className="space-y-2">
          <Label htmlFor="phoneNumber">Số điện thoại</Label>
          <Input
            id="phoneNumber"
            type="tel"
            placeholder="0912345678"
            disabled={isPending}
            aria-invalid={!!form.formState.errors.phoneNumber}
            {...form.register("phoneNumber")}
          />
        </div>

        {isEdit && (
          <div className="flex items-center justify-between rounded-lg border p-4">
            <div className="space-y-0.5">
              <Label htmlFor="isActive">Trạng thái hoạt động</Label>
              <p className="text-sm text-muted-foreground">
                Tắt thì khách hàng không đăng nhập được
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
          <Button variant="outline" onClick={onClose} disabled={isPending}>Huỷ</Button>
          <Button type="submit" disabled={isPending}>
            {isPending ? "Đang lưu…" : isEdit ? "Lưu" : "Thêm"}
          </Button>
        </DialogFooter>
      </form>
    </>
  );
}
