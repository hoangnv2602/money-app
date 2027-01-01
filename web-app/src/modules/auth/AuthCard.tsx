import { Logo } from "@/core/layouts/Logo"
import type { ReactNode } from "react"
import { errorMessage } from "@/shared/lib/http"
import { en, plural, t } from "@/shared/lib/i18n"

export const authLink = "font-medium text-primary hover:underline"

/** Server đòi đúng từng này; kiểm ở đây để khỏi chờ một lượt gửi. */
export const MIN_PASSWORD = 6

export const lastSeen = (days: number) => (days <= 0 ? t("Dùng hôm nay", "Used today") : t(`Dùng ${days} ngày trước`, en`Used ${plural(days, "day")} ago`))

export const AuthCard = ({ title, subtitle, children }: { title: string; subtitle?: string; children: ReactNode }) => (
  <main className="grid min-h-dvh place-items-center p-4">
    <div className="w-full max-w-sm">
      <Logo className="mx-auto mb-6 size-16 text-primary" />
      <h1 className="text-center text-2xl font-bold">{title}</h1>
      {subtitle && <p className="mt-1 text-center text-sm text-muted">{subtitle}</p>}
      {children}
    </div>
  </main>
)

export const FormError = ({ error }: { error: unknown }) =>
  error ? (
    <p role="alert" className="text-sm text-expense">
      {errorMessage(error)}
    </p>
  ) : null
