"use client";

import { useState } from "react";
import Link from "next/link";
import { useRouter, useSearchParams } from "next/navigation";
import { Loader2, CheckCircle, Eye, EyeOff } from "lucide-react";

import { Button } from "@/shared/ui/button";
import { Input } from "@/shared/ui/input";
import { Label } from "@/shared/ui/label";
import { authApi } from "@/modules/auth/api";

export function ResetPasswordForm() {
  const router = useRouter();
  const token = useSearchParams().get("token") ?? "";

  const [password, setPassword] = useState("");
  const [confirmPassword, setConfirmPassword] = useState("");
  const [showPassword, setShowPassword] = useState(false);
  const [isLoading, setIsLoading] = useState(false);
  const [isDone, setIsDone] = useState(false);
  const [error, setError] = useState("");

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setError("");

    if (password.length < 6) {
      setError("Mật khẩu phải có ít nhất 6 ký tự.");
      return;
    }
    if (password !== confirmPassword) {
      setError("Mật khẩu nhập lại không khớp.");
      return;
    }

    setIsLoading(true);
    try {
      await authApi.resetPassword({ token, newPassword: password });
      setIsDone(true);
    } catch (err) {
      // Token sai/hết hạn được API trả về kèm thông báo cụ thể
      setError(err instanceof Error ? err.message : "Không đặt lại được mật khẩu.");
    } finally {
      setIsLoading(false);
    }
  };

  if (!token) {
    return (
      <div className="space-y-4 text-center">
        <p className="text-sm text-destructive">
          Liên kết không hợp lệ — thiếu mã đặt lại mật khẩu.
        </p>
        <Link href="/forgot-password" className="text-sm text-primary hover:underline">
          Gửi lại email đặt lại mật khẩu
        </Link>
      </div>
    );
  }

  if (isDone) {
    return (
      <div className="space-y-4">
        <div className="flex justify-center">
          <CheckCircle className="h-12 w-12 text-success" />
        </div>
        <div className="text-center">
          <h3 className="text-lg font-semibold">Đã đổi mật khẩu</h3>
          <p className="text-sm text-muted-foreground mt-1">
            Bạn có thể đăng nhập bằng mật khẩu mới. Nếu dùng app trên điện thoại, hãy mở
            lại app để đăng nhập.
          </p>
        </div>
        <Button className="w-full" onClick={() => router.push("/login")}>
          Về trang đăng nhập quản trị
        </Button>
      </div>
    );
  }

  return (
    <form onSubmit={handleSubmit} className="space-y-4">
      <div className="space-y-2">
        <Label htmlFor="password">Mật khẩu mới</Label>
        <div className="relative">
          <Input
            id="password"
            type={showPassword ? "text" : "password"}
            aria-invalid={!!error}
            value={password}
            onChange={(e) => setPassword(e.target.value)}
            disabled={isLoading}
            autoComplete="new-password"
            required
          />
          <button
            type="button"
            onClick={() => setShowPassword((v) => !v)}
            className="absolute right-3 top-1/2 -translate-y-1/2 text-muted-foreground hover:text-foreground"
            aria-label={showPassword ? "Ẩn mật khẩu" : "Hiện mật khẩu"}
          >
            {showPassword ? <EyeOff className="h-4 w-4" /> : <Eye className="h-4 w-4" />}
          </button>
        </div>
      </div>

      <div className="space-y-2">
        <Label htmlFor="confirmPassword">Nhập lại mật khẩu</Label>
        <Input
          id="confirmPassword"
          type={showPassword ? "text" : "password"}
          aria-invalid={!!error}
          value={confirmPassword}
          onChange={(e) => setConfirmPassword(e.target.value)}
          disabled={isLoading}
          autoComplete="new-password"
          required
        />
      </div>

      {error && <p className="text-sm text-destructive">{error}</p>}

      <Button type="submit" className="w-full" disabled={isLoading}>
        {isLoading && <Loader2 className="mr-2 h-4 w-4 animate-spin" />}
        Đặt lại mật khẩu
      </Button>

      <p className="text-center text-sm text-muted-foreground">
        <Link href="/login" className="text-primary hover:underline">
          Về trang đăng nhập
        </Link>
      </p>
    </form>
  );
}
