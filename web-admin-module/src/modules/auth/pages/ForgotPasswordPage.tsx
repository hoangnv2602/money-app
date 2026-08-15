import { Card, CardContent, CardDescription, CardHeader, CardTitle } from "@/shared/ui/card";
import { ForgotPasswordForm } from "@/modules/auth/components";

/**
 * ForgotPasswordPage - Password reset request page
 */
export function ForgotPasswordPage() {
  return (
    <div className="min-h-screen flex items-center justify-center bg-gray-50 p-4">
      <div className="w-full max-w-md">
        {/* Logo */}
        <div className="text-center mb-8">
          <h1 className="text-3xl font-bold text-gray-900">Supper App</h1>
          <p className="text-gray-600 mt-2">Admin Dashboard</p>
        </div>

        <Card className="shadow-lg">
          <CardHeader className="space-y-1">
            <CardTitle className="text-2xl text-center">Forgot password?</CardTitle>
            <CardDescription className="text-center">
              No worries, we&apos;ll send you reset instructions
            </CardDescription>
          </CardHeader>
          <CardContent>
            <ForgotPasswordForm />
          </CardContent>
        </Card>

        {/* Footer */}
        <p className="text-center text-sm text-gray-500 mt-4">
          © 2026 Supper App. All rights reserved.
        </p>
      </div>
    </div>
  );
}
