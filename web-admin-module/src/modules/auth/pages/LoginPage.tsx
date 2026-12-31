import { AuthShell } from "@/modules/auth/components/AuthShell";
import { LoginForm } from "@/modules/auth/components";

/**
 * LoginPage - Main login page component
 */
export function LoginPage() {
  return (
    <AuthShell title="Welcome back" description="Enter your credentials to access your account">
      <LoginForm />
    </AuthShell>
  );
}
