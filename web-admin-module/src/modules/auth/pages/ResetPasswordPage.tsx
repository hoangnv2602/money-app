import { Suspense } from "react";
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from "@/shared/ui/card";
import { ResetPasswordForm } from "@/modules/auth/components";

/**
 * ResetPasswordPage — đích đến của link trong email đặt lại mật khẩu.
 */
export function ResetPasswordPage() {
  return (
    <div className="min-h-screen flex items-center justify-center bg-gray-50 p-4">
      <div className="w-full max-w-md">
        <div className="text-center mb-8">
          <h1 className="text-3xl font-bold text-gray-900">Supper App</h1>
          <p className="text-gray-600 mt-2">Admin Dashboard</p>
        </div>

        <Card className="shadow-lg">
          <CardHeader className="space-y-1">
            <CardTitle className="text-2xl text-center">Đặt lại mật khẩu</CardTitle>
            <CardDescription className="text-center">
              Nhập mật khẩu mới cho tài khoản của bạn
            </CardDescription>
          </CardHeader>
          <CardContent>
            {/* useSearchParams cần Suspense khi prerender tĩnh */}
            <Suspense fallback={null}>
              <ResetPasswordForm />
            </Suspense>
          </CardContent>
        </Card>

        <p className="text-center text-sm text-gray-500 mt-4">
          © 2026 Supper App. All rights reserved.
        </p>
      </div>
    </div>
  );
}
