"use client";

import { useState } from "react";
import Link from "next/link";
import { Loader2, CheckCircle } from "lucide-react";

import { Button } from "@/shared/ui/button";
import { Input } from "@/shared/ui/input";
import { Label } from "@/shared/ui/label";
import { authApi } from "@/modules/auth/api";

interface ForgotPasswordFormProps {
  onSuccess?: () => void;
}

export function ForgotPasswordForm({ onSuccess }: ForgotPasswordFormProps) {
  const [email, setEmail] = useState("");
  const [isLoading, setIsLoading] = useState(false);
  const [isSubmitted, setIsSubmitted] = useState(false);
  const [error, setError] = useState("");

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setError("");
    setIsLoading(true);

    try {
      await authApi.forgotPassword({ email });
      setIsSubmitted(true);
      onSuccess?.();
    } catch {
      setError("Có lỗi xảy ra, hãy thử lại.");
    } finally {
      setIsLoading(false);
    }
  };

  if (isSubmitted) {
    return (
      <div className="space-y-4">
        <div className="flex justify-center mb-4">
          <CheckCircle className="h-12 w-12 text-success" />
        </div>
        <div className="text-center">
          <h3 className="text-lg font-semibold">Kiểm tra email của bạn</h3>
          <p className="text-sm text-muted-foreground mt-1">
            Nếu có tài khoản với email này, hướng dẫn đặt lại mật khẩu đã được gửi tới <strong>{email}</strong>
          </p>
        </div>
        <p className="text-center text-sm text-muted-foreground">
          Không thấy email? Xem trong mục thư rác hoặc{" "}
          <button
            onClick={() => setIsSubmitted(false)}
            className="text-primary hover:underline"
          >
            gửi lại
          </button>
          .
        </p>
        <Link href="/login">
          <Button variant="outline" className="w-full">
            Về trang đăng nhập
          </Button>
        </Link>
      </div>
    );
  }

  return (
    <form onSubmit={handleSubmit} className="space-y-4">
      {/* Error Message */}
      {error && (
        <div className="p-3 rounded-xl bg-destructive/10 text-destructive text-sm">
          {error}
        </div>
      )}

      {/* Email Field */}
      <div className="space-y-2">
        <Label htmlFor="email">Email</Label>
        <Input
          id="email"
          type="email"
          placeholder="email@example.com"
          value={email}
          onChange={(e) => setEmail(e.target.value)}
          disabled={isLoading}
          required
        />
      </div>

      {/* Submit Button */}
      <Button type="submit" className="w-full" disabled={isLoading}>
        {isLoading && <Loader2 className="size-4 animate-spin" />}
        {isLoading ? "Đang gửi…" : "Đặt lại mật khẩu"}
      </Button>

      {/* Back to Login */}
      <p className="text-center text-sm text-muted-foreground">
        Nhớ mật khẩu rồi?{" "}
        <Link href="/login" className="text-primary hover:underline">
          Đăng nhập
        </Link>
      </p>
    </form>
  );
}
