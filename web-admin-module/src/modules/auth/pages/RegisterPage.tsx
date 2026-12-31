import { AuthShell } from "@/modules/auth/components/AuthShell";
import { RegisterForm } from "@/modules/auth/components";

/**
 * RegisterPage - Customer registration page (no role selection)
 */
export function RegisterPage() {
  return (
    <AuthShell title="Create an account" description="Enter your information to get started">
      <RegisterForm />
    </AuthShell>
  );
}
