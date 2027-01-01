import type { ReactNode } from "react";
import { WalletMinimal } from "lucide-react";

/** Khung chung của các trang chưa đăng nhập, theo màn đăng nhập của app: biểu tượng, tiêu đề, form, không thẻ. */
export function AuthShell({ title, description, children }: { title: string; description: string; children: ReactNode }) {
  return (
    <main className="flex min-h-screen items-center justify-center bg-background p-4">
      <div className="w-full max-w-sm">
        <WalletMinimal aria-hidden className="mx-auto mb-6 size-16 text-primary" />
        <h1 className="text-center text-2xl font-bold">{title}</h1>
        <p className="mt-1 mb-8 text-center text-sm text-muted-foreground">{description}</p>
        {children}
        <p className="mt-8 text-center text-xs text-muted-foreground">Supper App Quản trị</p>
      </div>
    </main>
  );
}
