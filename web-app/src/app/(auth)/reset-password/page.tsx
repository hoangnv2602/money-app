import { Suspense } from "react"
import { ResetPasswordPage } from "@/modules/auth"
import { pageTitle } from "@/shared/lib/serverLanguage"

// Vé nằm trên địa chỉ, không được lọt ra ngoài qua header Referer.
export const generateMetadata = pageTitle("Đặt mật khẩu mới", "Set a new password", { referrer: "no-referrer" })

export default function Page() {
  return (
    <Suspense>
      <ResetPasswordPage />
    </Suspense>
  )
}
