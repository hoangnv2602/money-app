import { Suspense } from "react";
import { AuthShell } from "@/modules/auth/components/AuthShell";
import { ResetPasswordForm } from "@/modules/auth/components";

/**
 * ResetPasswordPage — đích đến của link trong email đặt lại mật khẩu.
 */
export function ResetPasswordPage() {
  return (
    <AuthShell title="Đặt lại mật khẩu" description="Nhập mật khẩu mới cho tài khoản của bạn">
      {/* useSearchParams cần Suspense khi prerender tĩnh */}
            <Suspense fallback={null}>
              <ResetPasswordForm />
            </Suspense>
    </AuthShell>
  );
}
