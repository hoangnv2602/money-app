import { AuthShell } from "@/modules/auth/components/AuthShell";
import { RegisterForm } from "@/modules/auth/components";

/**
 * RegisterPage - Customer registration page (no role selection)
 */
export function RegisterPage() {
  return (
    <AuthShell title="Tạo tài khoản" description="Nhập thông tin của bạn">
      <RegisterForm />
    </AuthShell>
  );
}
