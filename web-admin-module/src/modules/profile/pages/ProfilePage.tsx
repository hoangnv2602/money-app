"use client"

import { useState, useSyncExternalStore } from "react"
import { useMutation } from "@tanstack/react-query"
import { toast } from "sonner"
import { User } from "lucide-react"

import { Card, CardContent, CardHeader, CardTitle } from "@/shared/ui/card"
import { Button } from "@/shared/ui/button"
import { Input } from "@/shared/ui/input"
import { Label } from "@/shared/ui/label"
import { authStore } from "@/modules/auth/store"
import { getUserInitials } from "@/modules/auth/utils"
import { authApi } from "@/modules/auth/api"
import { ChangePasswordCard } from "../components/ChangePasswordCard"

export function ProfilePage() {
  // Đọc thẳng từ auth store thay vì hardcode
  const authStatus = useSyncExternalStore(
    authStore.subscribe,
    authStore.getStatus,
    () => "pending" as const
  )
  const user = authStatus === "authed" ? authStore.user : null

  const [fullName, setFullName] = useState(user?.fullName ?? "")
  const [phoneNumber, setPhoneNumber] = useState(user?.phoneNumber ?? "")

  const updateProfile = useMutation({
    mutationFn: () => authApi.updateProfile({ fullName, phoneNumber }),
    onSuccess: ({ admin }) => {
      authStore.updateUser({ fullName: admin.fullName, phoneNumber: admin.phoneNumber })
      toast.success("Đã lưu thông tin cá nhân")
    },
    onError: (error: Error) => toast.error(error.message),
  })

  if (!user) {
    return (
      <div className="flex items-center justify-center h-64">
        <div className="animate-spin rounded-full h-8 w-8 border-b-2 border-primary"></div>
      </div>
    )
  }

  const isUnchanged =
    fullName === (user.fullName ?? "") && phoneNumber === (user.phoneNumber ?? "")

  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-2xl font-bold">Hồ sơ</h1>
        <p className="text-sm text-muted-foreground mt-1">Thông tin tài khoản của bạn</p>
      </div>

      <Card>
        <CardHeader>
          <CardTitle>Thông tin cá nhân</CardTitle>
        </CardHeader>
        <CardContent className="space-y-4">
          <div className="flex items-center gap-4">
            <div className="flex items-center justify-center size-16 rounded-full bg-primary/10">
              {user.fullName ? (
                <span className="text-lg font-bold text-primary">
                  {getUserInitials(user.fullName)}
                </span>
              ) : (
                <User className="size-8 text-muted-foreground" />
              )}
            </div>
            <div>
              <p className="font-medium">{user.fullName || "—"}</p>
              <p className="text-sm text-muted-foreground">{user.email}</p>
              {user.roleName && (
                <p className="text-xs text-muted-foreground mt-0.5">{user.roleName}</p>
              )}
            </div>
          </div>

          <div className="grid gap-4 sm:grid-cols-2">
            <div className="space-y-2">
              <Label htmlFor="name">Họ tên</Label>
              <Input
                id="name"
                value={fullName}
                onChange={(e) => setFullName(e.target.value)}
                disabled={updateProfile.isPending}
              />
            </div>
            <div className="space-y-2">
              <Label htmlFor="email">Email</Label>
              <Input id="email" type="email" value={user.email} disabled />
            </div>
            <div className="space-y-2">
              <Label htmlFor="phone">Số điện thoại</Label>
              <Input
                id="phone"
                value={phoneNumber}
                onChange={(e) => setPhoneNumber(e.target.value)}
                disabled={updateProfile.isPending}
              />
            </div>
          </div>

          <Button
            onClick={() => updateProfile.mutate()}
            disabled={updateProfile.isPending || isUnchanged}
          >
            {updateProfile.isPending ? "Đang lưu..." : "Lưu thay đổi"}
          </Button>
        </CardContent>
      </Card>

      <ChangePasswordCard />
    </div>
  )
}
