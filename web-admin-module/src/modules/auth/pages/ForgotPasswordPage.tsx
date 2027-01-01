import { AuthShell } from "@/modules/auth/components/AuthShell";
import { ForgotPasswordForm } from "@/modules/auth/components";

/**
 * ForgotPasswordPage - Password reset request page
 */
export function ForgotPasswordPage() {
  return (
    <AuthShell title="Quên mật khẩu?" description="Nhập email để nhận hướng dẫn đặt lại mật khẩu">
      <ForgotPasswordForm />
    </AuthShell>
  );
}
