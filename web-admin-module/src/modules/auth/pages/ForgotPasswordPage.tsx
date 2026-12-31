import { AuthShell } from "@/modules/auth/components/AuthShell";
import { ForgotPasswordForm } from "@/modules/auth/components";

/**
 * ForgotPasswordPage - Password reset request page
 */
export function ForgotPasswordPage() {
  return (
    <AuthShell title="Forgot password?" description="No worries, we&apos;ll send you reset instructions">
      <ForgotPasswordForm />
    </AuthShell>
  );
}
