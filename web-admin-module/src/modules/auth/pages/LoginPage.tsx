import { AuthShell } from "@/modules/auth/components/AuthShell";
import { LoginForm } from "@/modules/auth/components";

/**
 * LoginPage - Main login page component
 */
export function LoginPage() {
  return (
    <AuthShell title="Chào mừng trở lại" description="Đăng nhập để vào trang quản trị">
      <LoginForm />
    </AuthShell>
  );
}
