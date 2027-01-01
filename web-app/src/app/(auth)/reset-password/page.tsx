import type { Metadata } from "next"
import { Suspense } from "react"
import { ResetPasswordPage } from "@/modules/auth"

// Vé nằm trên địa chỉ, không được lọt ra ngoài qua header Referer.
export const metadata: Metadata = { title: "Đặt mật khẩu mới", referrer: "no-referrer" }

export default function Page() {
  return (
    <Suspense>
      <ResetPasswordPage />
    </Suspense>
  )
}
