import { Card, CardContent, CardDescription, CardHeader, CardTitle } from "@/shared/ui/card";
import { RegisterForm } from "@/modules/auth/components";

/**
 * RegisterPage - Customer registration page (no role selection)
 */
export function RegisterPage() {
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
            <CardTitle className="text-2xl text-center">Create an account</CardTitle>
            <CardDescription className="text-center">
              Enter your information to get started
            </CardDescription>
          </CardHeader>
          <CardContent>
            <RegisterForm />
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
