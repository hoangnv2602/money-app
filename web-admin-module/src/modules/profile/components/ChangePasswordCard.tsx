"use client"

import { useForm } from "react-hook-form"
import { zodResolver } from "@hookform/resolvers/zod"
import { useMutation } from "@tanstack/react-query"
import { toast } from "sonner"
import { z } from "zod"
import { authApi } from "@/modules/auth/api"
import { Button } from "@/shared/ui/button"
import { Card, CardContent, CardHeader, CardTitle } from "@/shared/ui/card"
import { Input } from "@/shared/ui/input"
import { Label } from "@/shared/ui/label"

const schema = z
  .object({
    currentPassword: z.string().min(1, "Chưa nhập mật khẩu hiện tại"),
    newPassword: z.string().min(6, "Mật khẩu phải có ít nhất 6 ký tự"),
    confirmPassword: z.string(),
  })
  .refine((data) => data.newPassword === data.confirmPassword, {
    path: ["confirmPassword"],
    message: "Hai mật khẩu mới không giống nhau",
  })

const fields = [
  { name: "currentPassword", label: "Mật khẩu hiện tại", autoComplete: "current-password" },
  { name: "newPassword", label: "Mật khẩu mới", autoComplete: "new-password" },
  { name: "confirmPassword", label: "Nhập lại mật khẩu mới", autoComplete: "new-password" },
] as const

export function ChangePasswordCard() {
  const { register, handleSubmit, reset, formState: { errors } } = useForm<z.infer<typeof schema>>({
    resolver: zodResolver(schema),
    defaultValues: { currentPassword: "", newPassword: "", confirmPassword: "" },
  })

  const changePassword = useMutation({
    mutationFn: authApi.changePassword,
    onSuccess: () => {
      reset()
      toast.success("Đã đổi mật khẩu")
    },
    onError: (error: Error) => toast.error(error.message),
  })

  return (
    <Card>
      <CardHeader>
        <CardTitle>Đổi mật khẩu</CardTitle>
      </CardHeader>
      <CardContent>
        <form
          onSubmit={handleSubmit(({ currentPassword, newPassword }) => changePassword.mutate({ currentPassword, newPassword }))}
          className="space-y-4"
        >
          <div className="grid gap-4 sm:grid-cols-3">
            {fields.map(({ name, label, autoComplete }) => (
              <div key={name} className="space-y-2">
                <Label htmlFor={name}>{label}</Label>
                <Input
                  id={name}
                  type="password"
                  autoComplete={autoComplete}
                  disabled={changePassword.isPending}
                  aria-invalid={!!errors[name]}
                  {...register(name)}
                />
                {errors[name] && <p className="text-sm text-destructive">{errors[name].message}</p>}
              </div>
            ))}
          </div>
          <Button type="submit" disabled={changePassword.isPending}>
            {changePassword.isPending ? "Đang lưu…" : "Đổi mật khẩu"}
          </Button>
        </form>
      </CardContent>
    </Card>
  )
}
