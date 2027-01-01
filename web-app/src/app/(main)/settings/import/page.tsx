import type { Metadata } from "next"
import { ImportPage } from "@/modules/data-files"

export const metadata: Metadata = { title: "Nhập từ file" }

export default function Page() {
  return <ImportPage />
}
